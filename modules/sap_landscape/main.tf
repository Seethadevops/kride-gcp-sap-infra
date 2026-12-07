locals {
  dr_app_desired_status = var.dr_app_pilot_light ? "TERMINATED" : "RUNNING"

  # Standardized App / Add-on VMs (Uniformly modeled to avoid resource duplication)
  app_vms = {
    "vm-kride-dc-01-addon" = {
      project      = var.nonprod_project_id
      zone         = var.dc_zones[0]
      region       = var.dc_region
      machine_type = var.sap_sizing.addon_win_machine_type
      image        = var.os_images.windows_image
      boot_gb      = var.sap_sizing.addon_win_boot_gb
      data_gb      = var.sap_sizing.addon_win_data_gb
      subnet_id    = var.dc_nonprod_subnet_id
      sa_email     = var.nonprod_sap_sa_email
      tags         = ["sap-vm", "sap-nonprod", "sap-addon"]
      labels       = merge(var.nonprod_labels, { sap_role = "addon-win" })
      status       = "RUNNING"
      os_type      = "windows"
    }
    "vm-kride-dc-03-qaapp" = {
      project      = var.nonprod_project_id
      zone         = var.dc_zones[0]
      region       = var.dc_region
      machine_type = var.sap_sizing.qa_app_machine_type
      image        = var.os_images.sles_for_sap_image
      boot_gb      = var.sap_sizing.qa_app_boot_gb
      data_gb      = var.sap_sizing.qa_app_data_gb
      subnet_id    = var.dc_nonprod_subnet_id
      sa_email     = var.nonprod_sap_sa_email
      tags         = ["sap-vm", "sap-nonprod", "sap-app"]
      labels       = merge(var.nonprod_labels, { sap_role = "qa-app" })
      status       = "RUNNING"
      os_type      = "linux"
    }
    "vm-kride-dc-04-prodapp1" = {
      project      = var.prod_project_id
      zone         = var.dc_zones[0]
      region       = var.dc_region
      machine_type = var.sap_sizing.prod_app_machine_type
      image        = var.os_images.sles_for_sap_image
      boot_gb      = var.sap_sizing.prod_app_boot_gb
      data_gb      = var.sap_sizing.prod_app1_data_gb
      subnet_id    = var.dc_prod_app_subnet_id
      sa_email     = var.prod_sap_sa_email
      tags         = ["sap-vm", "sap-prod", "sap-app"]
      labels       = merge(var.prod_labels, { sap_role = "prod-app1" })
      status       = "RUNNING"
      os_type      = "linux"
    }
    "vm-kride-dc-05-prodapp2" = {
      project      = var.prod_project_id
      zone         = var.dc_zones[1]
      region       = var.dc_region
      machine_type = var.sap_sizing.prod_app_machine_type
      image        = var.os_images.sles_for_sap_image
      boot_gb      = var.sap_sizing.prod_app_boot_gb
      data_gb      = var.sap_sizing.prod_app2_data_gb
      subnet_id    = var.dc_prod_app_subnet_id
      sa_email     = var.prod_sap_sa_email
      tags         = ["sap-vm", "sap-prod", "sap-app"]
      labels       = merge(var.prod_labels, { sap_role = "prod-app2" })
      status       = "RUNNING"
      os_type      = "linux"
    }
    "vm-kride-dc-06-prodascs" = {
      project      = var.prod_project_id
      zone         = var.dc_zones[0]
      region       = var.dc_region
      machine_type = var.sap_sizing.prod_ascs_machine_type
      image        = var.os_images.sles_for_sap_image
      boot_gb      = var.sap_sizing.prod_ascs_boot_gb
      data_gb      = var.sap_sizing.prod_ascs_data_gb
      subnet_id    = var.dc_prod_app_subnet_id
      sa_email     = var.prod_sap_sa_email
      tags         = ["sap-vm", "sap-prod", "sap-app"]
      labels       = merge(var.prod_labels, { sap_role = "prod-ascs" })
      status       = "RUNNING"
      os_type      = "linux"
    }
    "vm-kride-dr-01-prodapp1" = {
      project      = var.prod_project_id
      zone         = var.dr_zones[0]
      region       = var.dr_region
      machine_type = var.sap_sizing.prod_app_machine_type
      image        = var.os_images.sles_for_sap_image
      boot_gb      = var.sap_sizing.prod_app_boot_gb
      data_gb      = var.sap_sizing.prod_app1_data_gb
      subnet_id    = var.dr_prod_app_subnet_id
      sa_email     = var.prod_sap_sa_email
      tags         = ["sap-vm", "sap-dr", "sap-app"]
      labels       = merge(var.dr_labels, { sap_role = "dr-app1" })
      status       = local.dr_app_desired_status
      os_type      = "linux"
    }
    "vm-kride-dr-02-prodapp2" = {
      project      = var.prod_project_id
      zone         = var.dr_zones[1]
      region       = var.dr_region
      machine_type = var.sap_sizing.prod_app_machine_type
      image        = var.os_images.sles_for_sap_image
      boot_gb      = var.sap_sizing.prod_app_boot_gb
      data_gb      = var.sap_sizing.prod_app2_data_gb
      subnet_id    = var.dr_prod_app_subnet_id
      sa_email     = var.prod_sap_sa_email
      tags         = ["sap-vm", "sap-dr", "sap-app"]
      labels       = merge(var.dr_labels, { sap_role = "dr-app2" })
      status       = local.dr_app_desired_status
      os_type      = "linux"
    }
    "vm-kride-dr-03-prodascs" = {
      project      = var.prod_project_id
      zone         = var.dr_zones[0]
      region       = var.dr_region
      machine_type = var.sap_sizing.prod_ascs_machine_type
      image        = var.os_images.sles_for_sap_image
      boot_gb      = var.sap_sizing.prod_ascs_boot_gb
      data_gb      = var.sap_sizing.prod_ascs_data_gb
      subnet_id    = var.dr_prod_app_subnet_id
      sa_email     = var.prod_sap_sa_email
      tags         = ["sap-vm", "sap-dr", "sap-app"]
      labels       = merge(var.dr_labels, { sap_role = "dr-ascs" })
      status       = local.dr_app_desired_status
      os_type      = "linux"
    }
  }

  # SAP HANA Database Nodes (Dev, Prod Primary, Optional Prod HA, DR)
  hana_vms = merge(
    {
      "vm-kride-dc-02-devhana" = {
        project      = var.nonprod_project_id
        zone         = var.dc_zones[0]
        region       = var.dc_region
        machine_type = var.sap_sizing.dev_hana_machine_type
        boot_gb      = var.sap_sizing.dev_hana_boot_gb
        data_gb      = var.sap_sizing.dev_hana_data_gb
        log_gb       = var.sap_sizing.dev_hana_log_gb
        shared_gb    = var.sap_sizing.dev_hana_shared_gb
        usrsap_gb    = var.sap_sizing.dev_hana_usrsap_gb
        backup_gb    = var.sap_sizing.dev_hana_backup_gb
        data_type    = "pd-balanced"
        log_type     = "pd-balanced"
        subnet_id    = var.dc_nonprod_subnet_id
        sa_email     = var.nonprod_sap_sa_email
        tags         = ["sap-vm", "sap-nonprod", "sap-hana"]
        labels       = merge(var.nonprod_labels, { sap_role = "dev-hana" })
      }
      "vm-kride-dc-07-prodhana" = {
        project      = var.prod_project_id
        zone         = var.dc_zones[0]
        region       = var.dc_region
        machine_type = var.sap_sizing.prod_hana_machine_type
        boot_gb      = var.sap_sizing.prod_hana_boot_gb
        data_gb      = var.sap_sizing.prod_hana_data_gb
        log_gb       = var.sap_sizing.prod_hana_log_gb
        shared_gb    = var.sap_sizing.prod_hana_shared_gb
        usrsap_gb    = var.sap_sizing.prod_hana_usrsap_gb
        backup_gb    = 0
        data_type    = var.sap_sizing.prod_hana_disk_type
        log_type     = var.sap_sizing.prod_hana_disk_type
        subnet_id    = var.dc_prod_hana_subnet_id
        sa_email     = var.prod_sap_sa_email
        tags         = ["sap-vm", "sap-prod", "sap-hana"]
        labels       = merge(var.prod_labels, { sap_role = "prod-hana" })
      }
      "vm-kride-dr-04-drhana" = {
        project      = var.prod_project_id
        zone         = var.dr_zones[0]
        region       = var.dr_region
        machine_type = var.sap_sizing.prod_hana_machine_type
        boot_gb      = var.sap_sizing.prod_hana_boot_gb
        data_gb      = var.sap_sizing.prod_hana_data_gb
        log_gb       = var.sap_sizing.prod_hana_log_gb
        shared_gb    = var.sap_sizing.prod_hana_shared_gb
        usrsap_gb    = var.sap_sizing.prod_hana_usrsap_gb
        backup_gb    = 0
        data_type    = var.sap_sizing.prod_hana_disk_type
        log_type     = var.sap_sizing.prod_hana_disk_type
        subnet_id    = var.dr_prod_hana_subnet_id
        sa_email     = var.prod_sap_sa_email
        tags         = ["sap-vm", "sap-dr", "sap-hana"]
        labels       = merge(var.dr_labels, { sap_role = "dr-hana" })
      }
    },
    var.enable_dc_hana_ha_node ? {
      "vm-kride-dc-07b-prodhana-ha" = {
        project      = var.prod_project_id
        zone         = var.dc_zones[1]
        region       = var.dc_region
        machine_type = var.sap_sizing.prod_hana_machine_type
        boot_gb      = var.sap_sizing.prod_hana_boot_gb
        data_gb      = var.sap_sizing.prod_hana_data_gb
        log_gb       = var.sap_sizing.prod_hana_log_gb
        shared_gb    = var.sap_sizing.prod_hana_shared_gb
        usrsap_gb    = var.sap_sizing.prod_hana_usrsap_gb
        backup_gb    = 0
        data_type    = var.sap_sizing.prod_hana_disk_type
        log_type     = var.sap_sizing.prod_hana_disk_type
        subnet_id    = var.dc_prod_hana_subnet_id
        sa_email     = var.prod_sap_sa_email
        tags         = ["sap-vm", "sap-prod", "sap-hana"]
        labels       = merge(var.prod_labels, { sap_role = "prod-hana-ha" })
      }
    } : {}
  )
}

###############################################################################
# Snapshot Schedules (DC Mumbai & DR Delhi)
###############################################################################

resource "google_compute_resource_policy" "dc_prod_snapshot" {
  project = var.prod_project_id
  name    = "pol-kride-dc-prod-daily-snap"
  region  = var.dc_region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = var.snapshot_start_time_utc
      }
    }
    retention_policy {
      max_retention_days    = var.snapshot_retention_days
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }
    snapshot_properties {
      storage_locations = [var.dc_region]
      guest_flush       = true
    }
  }
}

resource "google_compute_resource_policy" "dc_nonprod_snapshot" {
  project = var.nonprod_project_id
  name    = "pol-kride-dc-nonprod-daily-snap"
  region  = var.dc_region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = var.snapshot_start_time_utc
      }
    }
    retention_policy {
      max_retention_days    = var.snapshot_retention_days
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }
    snapshot_properties {
      storage_locations = [var.dc_region]
      guest_flush       = true
    }
  }
}

resource "google_compute_resource_policy" "dr_prod_snapshot" {
  project = var.prod_project_id
  name    = "pol-kride-dr-prod-daily-snap"
  region  = var.dr_region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = var.snapshot_start_time_utc
      }
    }
    retention_policy {
      max_retention_days    = var.snapshot_retention_days
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }
    snapshot_properties {
      storage_locations = [var.dr_region]
      guest_flush       = true
    }
  }
}

###############################################################################
# SAP Application & Add-on VMs
###############################################################################

resource "google_compute_disk" "app_data" {
  for_each = local.app_vms

  project = each.value.project
  name    = "disk-${each.key}-data"
  type    = "pd-balanced"
  zone    = each.value.zone
  size    = each.value.data_gb
  labels  = each.value.labels
}

resource "google_compute_disk_resource_policy_attachment" "app_data_snap" {
  for_each = local.app_vms

  project = each.value.project
  name = (
    each.value.project == var.nonprod_project_id
    ? google_compute_resource_policy.dc_nonprod_snapshot.name
    : (each.value.region == var.dc_region
      ? google_compute_resource_policy.dc_prod_snapshot.name
    : google_compute_resource_policy.dr_prod_snapshot.name)
  )
  disk = google_compute_disk.app_data[each.key].name
  zone = each.value.zone
}

resource "google_compute_instance" "app_vm" {
  for_each = local.app_vms

  project        = each.value.project
  name           = each.key
  machine_type   = each.value.machine_type
  zone           = each.value.zone
  desired_status = each.value.status
  tags           = each.value.tags
  labels         = each.value.labels

  boot_disk {
    initialize_params {
      image = each.value.image
      size  = each.value.boot_gb
      type  = "pd-balanced"
    }
  }

  attached_disk {
    source      = google_compute_disk.app_data[each.key].id
    device_name = "sap-data"
  }

  network_interface {
    subnetwork = each.value.subnet_id
  }

  service_account {
    email  = each.value.sa_email
    scopes = ["cloud-platform"]
  }

  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  metadata = {
    enable-oslogin         = each.value.os_type == "linux" ? "TRUE" : "FALSE"
    block-project-ssh-keys = "TRUE"
    serial-port-enable     = "FALSE"
  }

  lifecycle {
    ignore_changes = [metadata["windows-keys"]]
  }
}

###############################################################################
# SAP HANA Database VMs & SAP-Certified Disk Layouts
###############################################################################

resource "google_compute_disk" "hana_data" {
  for_each = local.hana_vms

  project = each.value.project
  name    = "disk-${each.key}-hana-data"
  type    = each.value.data_type
  zone    = each.value.zone
  size    = each.value.data_gb
  labels  = merge(each.value.labels, { volume = "hana-data" })
}

resource "google_compute_disk" "hana_log" {
  for_each = local.hana_vms

  project = each.value.project
  name    = "disk-${each.key}-hana-log"
  type    = each.value.log_type
  zone    = each.value.zone
  size    = each.value.log_gb
  labels  = merge(each.value.labels, { volume = "hana-log" })
}

resource "google_compute_disk" "hana_shared" {
  for_each = local.hana_vms

  project = each.value.project
  name    = "disk-${each.key}-hana-shared"
  type    = "pd-balanced"
  zone    = each.value.zone
  size    = each.value.shared_gb
  labels  = merge(each.value.labels, { volume = "hana-shared" })
}

resource "google_compute_disk" "hana_usrsap" {
  for_each = local.hana_vms

  project = each.value.project
  name    = "disk-${each.key}-usr-sap"
  type    = "pd-balanced"
  zone    = each.value.zone
  size    = each.value.usrsap_gb
  labels  = merge(each.value.labels, { volume = "usr-sap" })
}

resource "google_compute_disk" "hana_backup" {
  for_each = { for k, v in local.hana_vms : k => v if v.backup_gb > 0 }

  project = each.value.project
  name    = "disk-${each.key}-hana-backup"
  type    = "pd-balanced"
  zone    = each.value.zone
  size    = each.value.backup_gb
  labels  = merge(each.value.labels, { volume = "hana-backup" })
}

resource "google_compute_instance" "hana_vm" {
  for_each = local.hana_vms

  project      = each.value.project
  name         = each.key
  machine_type = each.value.machine_type
  zone         = each.value.zone
  tags         = each.value.tags
  labels       = each.value.labels

  boot_disk {
    initialize_params {
      image = var.os_images.sles_for_sap_image
      size  = each.value.boot_gb
      type  = "pd-balanced"
    }
  }

  attached_disk {
    source      = google_compute_disk.hana_data[each.key].id
    device_name = "hana-data"
  }

  attached_disk {
    source      = google_compute_disk.hana_log[each.key].id
    device_name = "hana-log"
  }

  attached_disk {
    source      = google_compute_disk.hana_shared[each.key].id
    device_name = "hana-shared"
  }

  attached_disk {
    source      = google_compute_disk.hana_usrsap[each.key].id
    device_name = "usr-sap"
  }

  dynamic "attached_disk" {
    for_each = each.value.backup_gb > 0 ? [1] : []
    content {
      source      = google_compute_disk.hana_backup[each.key].id
      device_name = "hana-backup"
    }
  }

  network_interface {
    subnetwork = each.value.subnet_id
  }

  service_account {
    email  = each.value.sa_email
    scopes = ["cloud-platform"]
  }

  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  metadata = {
    enable-oslogin         = "TRUE"
    block-project-ssh-keys = "TRUE"
    serial-port-enable     = "FALSE"
  }
}
