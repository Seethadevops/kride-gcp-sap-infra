locals {
  # Standardized App / Add-on VMs provisioned via Google Verified VM Modules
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
      os_type      = "windows"
      is_dr_app    = false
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
      os_type      = "linux"
      is_dr_app    = false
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
      os_type      = "linux"
      is_dr_app    = false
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
      os_type      = "linux"
      is_dr_app    = false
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
      os_type      = "linux"
      is_dr_app    = false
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
      os_type      = "linux"
      is_dr_app    = true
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
      os_type      = "linux"
      is_dr_app    = true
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
      os_type      = "linux"
      is_dr_app    = true
    }
  }

  # SAP HANA Database VMs (Dev, Prod Primary, Optional Prod HA, DR)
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
# Snapshot Schedules (DC Mumbai & DR Delhi) & Optional Pilot-Light Schedule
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

# Optional daily stop schedule for DR Application servers when pilot-light mode is enabled
resource "google_compute_resource_policy" "dr_pilot_light_schedule" {
  count   = var.dr_app_pilot_light ? 1 : 0
  project = var.prod_project_id
  name    = "pol-kride-dr-pilot-light-stop"
  region  = var.dr_region

  instance_schedule_policy {
    vm_stop_schedule {
      schedule = "0 20 * * *"
    }
    time_zone = "Asia/Kolkata"
  }
}

###############################################################################
# Google Verified Modules: VM Instance Templates & Compute Instances (SAP Apps)
###############################################################################

module "app_vm_template" {
  for_each = local.app_vms
  source   = "terraform-google-modules/vm/google//modules/instance_template"
  version  = "~> 13.0"

  project_id          = each.value.project
  region              = each.value.region
  name_prefix         = "tpl-${each.key}"
  machine_type        = each.value.machine_type
  subnetwork          = each.value.subnet_id
  subnetwork_project  = var.prod_project_id
  source_image        = each.value.image
  disk_size_gb        = each.value.boot_gb
  disk_type           = "pd-balanced"
  auto_delete         = true
  tags                = each.value.tags
  labels              = each.value.labels
  automatic_restart   = true
  on_host_maintenance = "MIGRATE"

  service_account = {
    email  = each.value.sa_email
    scopes = ["cloud-platform"]
  }
  create_service_account = false

  enable_shielded_vm = true
  shielded_instance_config = {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  disk_resource_policies = [
    each.value.project == var.nonprod_project_id
    ? google_compute_resource_policy.dc_nonprod_snapshot.name
    : (each.value.region == var.dc_region
      ? google_compute_resource_policy.dc_prod_snapshot.name
    : google_compute_resource_policy.dr_prod_snapshot.name)
  ]

  additional_disks = [
    {
      device_name  = "sap-data"
      disk_size_gb = each.value.data_gb
      disk_type    = "pd-balanced"
      auto_delete  = false
      boot         = false
      disk_labels  = each.value.labels
    }
  ]

  metadata = {
    enable-oslogin         = each.value.os_type == "linux" ? "TRUE" : "FALSE"
    block-project-ssh-keys = "TRUE"
    serial-port-enable     = "FALSE"
  }
}

module "app_vm" {
  for_each = local.app_vms
  source   = "terraform-google-modules/vm/google//modules/compute_instance"
  version  = "~> 13.0"

  region              = each.value.region
  zone                = each.value.zone
  num_instances       = 1
  hostname            = each.key
  add_hostname_suffix = false
  instance_template   = module.app_vm_template[each.key].self_link
  subnetwork          = each.value.subnet_id
  subnetwork_project  = var.prod_project_id
  resource_policies   = (each.value.is_dr_app && var.dr_app_pilot_light) ? [google_compute_resource_policy.dr_pilot_light_schedule[0].self_link] : []
}

###############################################################################
# Google Verified Modules: VM Instance Templates & Compute Instances (SAP HANA)
###############################################################################

module "hana_vm_template" {
  for_each = local.hana_vms
  source   = "terraform-google-modules/vm/google//modules/instance_template"
  version  = "~> 13.0"

  project_id          = each.value.project
  region              = each.value.region
  name_prefix         = "tpl-${each.key}"
  machine_type        = each.value.machine_type
  subnetwork          = each.value.subnet_id
  subnetwork_project  = var.prod_project_id
  source_image        = var.os_images.sles_for_sap_image
  disk_size_gb        = each.value.boot_gb
  disk_type           = "pd-balanced"
  auto_delete         = true
  tags                = each.value.tags
  labels              = each.value.labels
  automatic_restart   = true
  on_host_maintenance = "MIGRATE"

  service_account = {
    email  = each.value.sa_email
    scopes = ["cloud-platform"]
  }
  create_service_account = false

  enable_shielded_vm = true
  shielded_instance_config = {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  additional_disks = concat(
    [
      {
        device_name  = "hana-data"
        disk_size_gb = each.value.data_gb
        disk_type    = each.value.data_type
        auto_delete  = false
        boot         = false
        disk_labels  = merge(each.value.labels, { volume = "hana-data" })
      },
      {
        device_name  = "hana-log"
        disk_size_gb = each.value.log_gb
        disk_type    = each.value.log_type
        auto_delete  = false
        boot         = false
        disk_labels  = merge(each.value.labels, { volume = "hana-log" })
      },
      {
        device_name  = "hana-shared"
        disk_size_gb = each.value.shared_gb
        disk_type    = "pd-balanced"
        auto_delete  = false
        boot         = false
        disk_labels  = merge(each.value.labels, { volume = "hana-shared" })
      },
      {
        device_name  = "usr-sap"
        disk_size_gb = each.value.usrsap_gb
        disk_type    = "pd-balanced"
        auto_delete  = false
        boot         = false
        disk_labels  = merge(each.value.labels, { volume = "usr-sap" })
      }
    ],
    each.value.backup_gb > 0 ? [
      {
        device_name  = "hana-backup"
        disk_size_gb = each.value.backup_gb
        disk_type    = "pd-balanced"
        auto_delete  = false
        boot         = false
        disk_labels  = merge(each.value.labels, { volume = "hana-backup" })
      }
    ] : []
  )

  metadata = {
    enable-oslogin         = "TRUE"
    block-project-ssh-keys = "TRUE"
    serial-port-enable     = "FALSE"
  }
}

module "hana_vm" {
  for_each = local.hana_vms
  source   = "terraform-google-modules/vm/google//modules/compute_instance"
  version  = "~> 13.0"

  region              = each.value.region
  zone                = each.value.zone
  num_instances       = 1
  hostname            = each.key
  add_hostname_suffix = false
  instance_template   = module.hana_vm_template[each.key].self_link
  subnetwork          = each.value.subnet_id
  subnetwork_project  = var.prod_project_id
}
