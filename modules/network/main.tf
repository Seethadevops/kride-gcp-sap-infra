###############################################################################
# Segmented Multi-VPC Architecture (Required for Multi-NIC FortiGate-VM)
###############################################################################

resource "google_compute_network" "untrust" {
  project                 = var.prod_project_id
  name                    = "vpc-kride-untrust"
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
}

resource "google_compute_network" "workload" {
  project                 = var.prod_project_id
  name                    = "vpc-kride-sap-workload"
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
}

resource "google_compute_network" "hasync" {
  project                 = var.prod_project_id
  name                    = "vpc-kride-hasync"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_network" "mgmt" {
  project                 = var.prod_project_id
  name                    = "vpc-kride-mgmt"
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
}

###############################################################################
# Shared VPC (Host: Prod/DR Project -> Service: Non-Prod Project)
###############################################################################

resource "google_compute_shared_vpc_host_project" "host" {
  project = var.prod_project_id
}

resource "google_compute_shared_vpc_service_project" "nonprod" {
  host_project    = google_compute_shared_vpc_host_project.host.project
  service_project = var.nonprod_project_id
}

data "google_project" "nonprod" {
  project_id = var.nonprod_project_id
}

###############################################################################
# DC (asia-south1 - Mumbai) Subnets
###############################################################################

resource "google_compute_subnetwork" "dc_untrust" {
  project                  = var.prod_project_id
  name                     = "snet-dc-untrust"
  ip_cidr_range            = var.network_cidrs.dc_untrust_cidr
  region                   = var.dc_region
  network                  = google_compute_network.untrust.id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_subnetwork" "dc_hasync" {
  project                  = var.prod_project_id
  name                     = "snet-dc-hasync"
  ip_cidr_range            = var.network_cidrs.dc_hasync_cidr
  region                   = var.dc_region
  network                  = google_compute_network.hasync.id
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "dc_mgmt" {
  project                  = var.prod_project_id
  name                     = "snet-dc-mgmt"
  ip_cidr_range            = var.network_cidrs.dc_mgmt_cidr
  region                   = var.dc_region
  network                  = google_compute_network.mgmt.id
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "dc_sap_prod_app" {
  project                  = var.prod_project_id
  name                     = "snet-dc-sap-prod-app"
  ip_cidr_range            = var.network_cidrs.dc_sap_prod_app_cidr
  region                   = var.dc_region
  network                  = google_compute_network.workload.id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_subnetwork" "dc_sap_prod_hana" {
  project                  = var.prod_project_id
  name                     = "snet-dc-sap-prod-hana"
  ip_cidr_range            = var.network_cidrs.dc_sap_prod_hana_cidr
  region                   = var.dc_region
  network                  = google_compute_network.workload.id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_subnetwork" "dc_sap_nonprod" {
  project                  = var.prod_project_id
  name                     = "snet-dc-sap-nonprod"
  ip_cidr_range            = var.network_cidrs.dc_sap_nonprod_cidr
  region                   = var.dc_region
  network                  = google_compute_network.workload.id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

# Allow Non-Prod project Compute Engine & Google APIs service agents to deploy VMs into Shared VPC nonprod subnet
resource "google_compute_subnetwork_iam_member" "nonprod_subnet_user" {
  for_each = toset([
    "serviceAccount:${data.google_project.nonprod.number}@cloudservices.gserviceaccount.com",
    "serviceAccount:service-${data.google_project.nonprod.number}@compute-system.iam.gserviceaccount.com"
  ])

  project    = var.prod_project_id
  region     = var.dc_region
  subnetwork = google_compute_subnetwork.dc_sap_nonprod.name
  role       = "roles/compute.networkUser"
  member     = each.value
}

###############################################################################
# DR (asia-south2 - Delhi) Subnets
###############################################################################

resource "google_compute_subnetwork" "dr_untrust" {
  project                  = var.prod_project_id
  name                     = "snet-dr-untrust"
  ip_cidr_range            = var.network_cidrs.dr_untrust_cidr
  region                   = var.dr_region
  network                  = google_compute_network.untrust.id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_subnetwork" "dr_mgmt" {
  project                  = var.prod_project_id
  name                     = "snet-dr-mgmt"
  ip_cidr_range            = var.network_cidrs.dr_mgmt_cidr
  region                   = var.dr_region
  network                  = google_compute_network.mgmt.id
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "dr_sap_prod_app" {
  project                  = var.prod_project_id
  name                     = "snet-dr-sap-prod-app"
  ip_cidr_range            = var.network_cidrs.dr_sap_prod_app_cidr
  region                   = var.dr_region
  network                  = google_compute_network.workload.id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_subnetwork" "dr_sap_prod_hana" {
  project                  = var.prod_project_id
  name                     = "snet-dr-sap-prod-hana"
  ip_cidr_range            = var.network_cidrs.dr_sap_prod_hana_cidr
  region                   = var.dr_region
  network                  = google_compute_network.workload.id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

###############################################################################
# Static External IPv4 Addresses (2 DC + 2 DR per BOM)
###############################################################################

resource "google_compute_address" "dc_ext_ip_1" {
  project      = var.prod_project_id
  name         = "eip-kride-dc-fgt-vip"
  region       = var.dc_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

resource "google_compute_address" "dc_ext_ip_2" {
  project      = var.prod_project_id
  name         = "eip-kride-dc-fgt-mgmt"
  region       = var.dc_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

resource "google_compute_address" "dr_ext_ip_1" {
  project      = var.prod_project_id
  name         = "eip-kride-dr-fgt-vip"
  region       = var.dr_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

resource "google_compute_address" "dr_ext_ip_2" {
  project      = var.prod_project_id
  name         = "eip-kride-dr-fgt-mgmt"
  region       = var.dr_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

###############################################################################
# Cloud Routers & Partner Interconnect (50 Mbps MPLS at Mumbai & Delhi)
###############################################################################

resource "google_compute_router" "dc_interconnect" {
  project = var.prod_project_id
  name    = "cr-kride-dc-mumbai"
  region  = var.dc_region
  network = google_compute_network.workload.id

  bgp {
    asn = var.partner_interconnect_config.dc_router_asn
  }
}

resource "google_compute_router" "dr_interconnect" {
  project = var.prod_project_id
  name    = "cr-kride-dr-delhi"
  region  = var.dr_region
  network = google_compute_network.workload.id

  bgp {
    asn = var.partner_interconnect_config.dr_router_asn
  }
}

resource "google_compute_interconnect_attachment" "dc_partner" {
  count = var.partner_interconnect_config.enable_attachments ? 1 : 0

  project                  = var.prod_project_id
  name                     = "vlan-kride-dc-mpls-50m"
  region                   = var.dc_region
  router                   = google_compute_router.dc_interconnect.id
  type                     = "PARTNER"
  edge_availability_domain = var.partner_interconnect_config.dc_edge_availability_domain
  bandwidth                = var.partner_interconnect_config.dc_vlan_bandwidth
  admin_enabled            = var.partner_interconnect_config.admin_enabled
}

resource "google_compute_interconnect_attachment" "dr_partner" {
  count = var.partner_interconnect_config.enable_attachments ? 1 : 0

  project                  = var.prod_project_id
  name                     = "vlan-kride-dr-mpls-50m"
  region                   = var.dr_region
  router                   = google_compute_router.dr_interconnect.id
  type                     = "PARTNER"
  edge_availability_domain = var.partner_interconnect_config.dr_edge_availability_domain
  bandwidth                = var.partner_interconnect_config.dr_vlan_bandwidth
  admin_enabled            = var.partner_interconnect_config.admin_enabled
}

###############################################################################
# Optional Cloud NAT (When OS Patching Egress Does Not Traverse FortiGate)
###############################################################################

resource "google_compute_router_nat" "dc_nat" {
  count = var.enable_cloud_nat ? 1 : 0

  project                            = var.prod_project_id
  name                               = "nat-kride-dc-sap"
  router                             = google_compute_router.dc_interconnect.name
  region                             = var.dc_region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.dc_sap_prod_app.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
  subnetwork {
    name                    = google_compute_subnetwork.dc_sap_prod_hana.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
  subnetwork {
    name                    = google_compute_subnetwork.dc_sap_nonprod.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

resource "google_compute_router_nat" "dr_nat" {
  count = var.enable_cloud_nat ? 1 : 0

  project                            = var.prod_project_id
  name                               = "nat-kride-dr-sap"
  router                             = google_compute_router.dr_interconnect.name
  region                             = var.dr_region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.dr_sap_prod_app.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
  subnetwork {
    name                    = google_compute_subnetwork.dr_sap_prod_hana.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

###############################################################################
# Least-Privilege VPC Firewall Rules
###############################################################################

# 1. IAP Tunnel Access (SSH/RDP) to SAP and Management VMs without Public IPs
resource "google_compute_firewall" "allow_iap_sap" {
  project       = var.prod_project_id
  name          = "fw-kride-workload-allow-iap"
  network       = google_compute_network.workload.id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["sap-vm"]

  allow {
    protocol = "tcp"
    ports    = ["22", "3389"]
  }
}

# 2. SAP Application <-> SAP HANA Database & ASCS/ERS Internal Traffic
resource "google_compute_firewall" "allow_sap_internal" {
  project   = var.prod_project_id
  name      = "fw-kride-workload-allow-sap-internal"
  network   = google_compute_network.workload.id
  direction = "INGRESS"
  priority  = 1100
  source_ranges = [
    var.network_cidrs.dc_sap_prod_app_cidr,
    var.network_cidrs.dc_sap_prod_hana_cidr,
    var.network_cidrs.dr_sap_prod_app_cidr,
    var.network_cidrs.dr_sap_prod_hana_cidr
  ]
  target_tags = ["sap-prod", "sap-dr"]

  allow {
    protocol = "tcp"
    ports = [
      "3200-3299",
      "3300-3399",
      "3600-3699",
      "30000-39999",
      "40000-49999",
      "50000-59999",
      "443",
      "8000-8443"
    ]
  }
}

# 3. Non-Prod Internal (Dev HANA <-> QA <-> Windows Add-on) Isolated from Prod
resource "google_compute_firewall" "allow_sap_nonprod_internal" {
  project       = var.prod_project_id
  name          = "fw-kride-workload-allow-nonprod-internal"
  network       = google_compute_network.workload.id
  direction     = "INGRESS"
  priority      = 1150
  source_ranges = [var.network_cidrs.dc_sap_nonprod_cidr]
  target_tags   = ["sap-nonprod"]

  allow {
    protocol = "tcp"
    ports = [
      "3200-3299",
      "3300-3399",
      "3600-3699",
      "30000-39999",
      "50000-59999",
      "443",
      "445",
      "8000-8443"
    ]
  }
}

# 4. On-Premises MPLS Users (Partner Interconnect) -> SAP App & Add-on
resource "google_compute_firewall" "allow_onprem_mpls_sap" {
  project       = var.prod_project_id
  name          = "fw-kride-workload-allow-onprem-sap"
  network       = google_compute_network.workload.id
  direction     = "INGRESS"
  priority      = 1200
  source_ranges = var.partner_interconnect_config.customer_onprem_cidrs
  target_tags   = ["sap-app", "sap-addon"]

  allow {
    protocol = "tcp"
    ports    = ["3200-3299", "3300-3399", "3600-3699", "443", "8000-8443"]
  }
}

# 5. Google Cloud Load Balancer & Health Check Probes
resource "google_compute_firewall" "allow_gcp_health_checks" {
  project       = var.prod_project_id
  name          = "fw-kride-workload-allow-lb-healthchecks"
  network       = google_compute_network.workload.id
  direction     = "INGRESS"
  priority      = 1300
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
  target_tags   = ["fortigate-vm", "sap-hana"]

  allow {
    protocol = "tcp"
  }
}

# 6. FortiGate HA Sync Traffic
resource "google_compute_firewall" "allow_hasync" {
  project       = var.prod_project_id
  name          = "fw-kride-hasync-allow-all"
  network       = google_compute_network.hasync.id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = [var.network_cidrs.dc_hasync_cidr]

  allow {
    protocol = "all"
  }
}
