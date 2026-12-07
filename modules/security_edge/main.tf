locals {
  fortigate_image = "projects/${var.fortigate_config.image_project}/global/images/family/${var.fortigate_config.image_family_or_name}"

  dc_fgt_nodes = {
    "dc-08-fgt-a" = {
      zone = var.dc_zones[0]
    }
    "dc-09-fgt-b" = {
      zone = var.dc_zones[1]
    }
  }
}

###############################################################################
# Edge Firewall Rules (Untrust & Management VPCs)
###############################################################################

# Untrust ingress: IPSec (UDP 500/4500, ESP), SSL VPN (443/10443), and GCP Health Checks
resource "google_compute_firewall" "untrust_vpn_ingress" {
  project       = var.prod_project_id
  name          = "fw-kride-untrust-allow-vpn"
  network       = var.untrust_vpc_id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["fortigate-vm"]

  allow {
    protocol = "udp"
    ports    = ["500", "4500"]
  }
  allow {
    protocol = "esp"
  }
  allow {
    protocol = "tcp"
    ports    = ["443", "10443"]
  }
}

resource "google_compute_firewall" "untrust_health_checks" {
  project       = var.prod_project_id
  name          = "fw-kride-untrust-allow-hc"
  network       = var.untrust_vpc_id
  direction     = "INGRESS"
  priority      = 1100
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
  target_tags   = ["fortigate-vm"]

  allow {
    protocol = "tcp"
    ports    = ["8008"]
  }
}

resource "google_compute_firewall" "mgmt_admin_ingress" {
  project       = var.prod_project_id
  name          = "fw-kride-mgmt-allow-admin"
  network       = var.mgmt_vpc_id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = var.fortigate_config.admin_allowed_cidrs
  target_tags   = ["fortigate-vm"]

  allow {
    protocol = "tcp"
    ports    = ["22", "443"]
  }
}

###############################################################################
# DC FortiGate-VM HA Pair (asia-south1-a & asia-south1-b)
###############################################################################

resource "google_compute_disk" "dc_fgt_log" {
  for_each = local.dc_fgt_nodes

  project = var.prod_project_id
  name    = "disk-${each.key}-log"
  type    = "pd-balanced"
  zone    = each.value.zone
  size    = var.fortigate_config.log_disk_size_gb
  labels  = var.labels
}

resource "google_compute_instance" "dc_fortigate" {
  for_each = local.dc_fgt_nodes

  project        = var.prod_project_id
  name           = each.key
  machine_type   = var.fortigate_config.machine_type
  zone           = each.value.zone
  can_ip_forward = true
  tags           = ["fortigate-vm", "fgt-dc"]
  labels = merge(var.labels, {
    role          = "vutm-firewall"
    license_model = lower(var.fortigate_config.license_model)
  })

  boot_disk {
    initialize_params {
      image = local.fortigate_image
      size  = var.fortigate_config.boot_disk_size_gb
      type  = "pd-balanced"
    }
  }

  attached_disk {
    source      = google_compute_disk.dc_fgt_log[each.key].id
    device_name = "fgt-log"
  }

  # NIC 0: Untrust (External / Internet / IPSec / SSL VPN)
  network_interface {
    subnetwork = var.dc_untrust_subnet_id
  }

  # NIC 1: Trust (SAP Workload VPC)
  network_interface {
    subnetwork = var.dc_trust_subnet_id
  }

  # NIC 2: HA Sync & Heartbeat
  network_interface {
    subnetwork = var.dc_hasync_subnet_id
  }

  # NIC 3: Management (attach static mgmt IP on primary node only)
  network_interface {
    subnetwork = var.dc_mgmt_subnet_id
    dynamic "access_config" {
      for_each = each.key == "dc-08-fgt-a" ? [1] : []
      content {
        nat_ip = var.dc_external_ips.mgmt_ip
      }
    }
  }

  service_account {
    email  = var.service_account_email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  metadata = {
    enable-oslogin     = "FALSE" # FortiOS manages its own SSH/GUI auth
    serial-port-enable = "TRUE"
  }

  lifecycle {
    ignore_changes = [metadata]
  }
}

resource "google_compute_instance_group" "dc_fgt_ig" {
  for_each = local.dc_fgt_nodes

  project   = var.prod_project_id
  name      = "ig-${each.key}"
  zone      = each.value.zone
  instances = [google_compute_instance.dc_fortigate[each.key].id]
}

###############################################################################
# DC External & Internal Passthrough Load Balancers (HA Failover)
###############################################################################

resource "google_compute_region_health_check" "fgt_dc_hc" {
  project = var.prod_project_id
  name    = "hc-kride-dc-fortigate"
  region  = var.dc_region

  http_health_check {
    port = 8008
  }
}

resource "google_compute_region_backend_service" "dc_fgt_ext_bes" {
  project               = var.prod_project_id
  name                  = "bes-kride-dc-fgt-ext"
  region                = var.dc_region
  protocol              = "UNSPECIFIED"
  load_balancing_scheme = "EXTERNAL"
  health_checks         = [google_compute_region_health_check.fgt_dc_hc.id]

  dynamic "backend" {
    for_each = local.dc_fgt_nodes
    content {
      group = google_compute_instance_group.dc_fgt_ig[backend.key].id
    }
  }
}

resource "google_compute_forwarding_rule" "dc_fgt_ext_fr" {
  project               = var.prod_project_id
  name                  = "fr-kride-dc-fgt-ext-vip"
  region                = var.dc_region
  ip_address            = var.dc_external_ips.vip_ip
  ip_protocol           = "L3_DEFAULT"
  all_ports             = true
  load_balancing_scheme = "EXTERNAL"
  backend_service       = google_compute_region_backend_service.dc_fgt_ext_bes.id
}

resource "google_compute_region_backend_service" "dc_fgt_int_bes" {
  project               = var.prod_project_id
  name                  = "bes-kride-dc-fgt-int"
  region                = var.dc_region
  protocol              = "UNSPECIFIED"
  load_balancing_scheme = "INTERNAL"
  network               = var.workload_vpc_id
  health_checks         = [google_compute_region_health_check.fgt_dc_hc.id]

  dynamic "backend" {
    for_each = local.dc_fgt_nodes
    content {
      group = google_compute_instance_group.dc_fgt_ig[backend.key].id
    }
  }
}

resource "google_compute_forwarding_rule" "dc_fgt_int_fr" {
  project               = var.prod_project_id
  name                  = "fr-kride-dc-fgt-int-vip"
  region                = var.dc_region
  ip_protocol           = "L3_DEFAULT"
  all_ports             = true
  load_balancing_scheme = "INTERNAL"
  network               = var.workload_vpc_id
  subnetwork            = var.dc_trust_subnet_id
  backend_service       = google_compute_region_backend_service.dc_fgt_int_bes.id
}

###############################################################################
# DR FortiGate-VM Single Instance (asia-south2-a)
###############################################################################

resource "google_compute_disk" "dr_fgt_log" {
  count = var.fortigate_config.enable_dr_fortigate ? 1 : 0

  project = var.prod_project_id
  name    = "disk-dr-05-fgt-log"
  type    = "pd-balanced"
  zone    = var.dr_zones[0]
  size    = var.fortigate_config.log_disk_size_gb
  labels  = var.labels
}

resource "google_compute_instance" "dr_fortigate" {
  count = var.fortigate_config.enable_dr_fortigate ? 1 : 0

  project        = var.prod_project_id
  name           = "dr-05-fgt-a"
  machine_type   = var.fortigate_config.machine_type
  zone           = var.dr_zones[0]
  can_ip_forward = true
  tags           = ["fortigate-vm", "fgt-dr"]
  labels = merge(var.labels, {
    environment   = "dr"
    role          = "vutm-firewall"
    license_model = lower(var.fortigate_config.license_model)
  })

  boot_disk {
    initialize_params {
      image = local.fortigate_image
      size  = var.fortigate_config.boot_disk_size_gb
      type  = "pd-balanced"
    }
  }

  attached_disk {
    source      = google_compute_disk.dr_fgt_log[0].id
    device_name = "fgt-log"
  }

  network_interface {
    subnetwork = var.dr_untrust_subnet_id
    access_config {
      nat_ip = var.dr_external_ips.vip_ip
    }
  }

  network_interface {
    subnetwork = var.dr_trust_subnet_id
  }

  network_interface {
    subnetwork = var.dr_mgmt_subnet_id
    access_config {
      nat_ip = var.dr_external_ips.mgmt_ip
    }
  }

  service_account {
    email  = var.service_account_email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  lifecycle {
    ignore_changes = [metadata]
  }
}

###############################################################################
# Cloud Armor Enterprise DDoS Protection Policy (DC & DR)
# NOTE: Requires Cloud Armor Enterprise enrollment on the project.
# Advanced Network DDoS protection secures External Passthrough NLBs once enrolled.
###############################################################################

resource "google_compute_region_security_policy" "ddos_policy_dc" {
  count = var.cloud_armor_config.enable_policy ? 1 : 0

  project     = var.prod_project_id
  name        = "secpol-kride-dc-ddos"
  region      = var.dc_region
  description = "Cloud Armor Network Edge policy for DC (Mumbai) perimeter"
  type        = "CLOUD_ARMOR_NETWORK"

  dynamic "ddos_protection_config" {
    for_each = var.cloud_armor_config.network_ddos_protection ? [1] : []
    content {
      ddos_protection = "ADVANCED"
    }
  }
}

resource "google_compute_region_security_policy" "ddos_policy_dr" {
  count = var.cloud_armor_config.enable_policy ? 1 : 0

  project     = var.prod_project_id
  name        = "secpol-kride-dr-ddos"
  region      = var.dr_region
  description = "Cloud Armor Network Edge policy for DR (Delhi) perimeter"
  type        = "CLOUD_ARMOR_NETWORK"

  dynamic "ddos_protection_config" {
    for_each = var.cloud_armor_config.network_ddos_protection ? [1] : []
    content {
      ddos_protection = "ADVANCED"
    }
  }
}
