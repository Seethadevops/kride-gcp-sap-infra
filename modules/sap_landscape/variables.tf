variable "prod_project_id" {
  type = string
}

variable "nonprod_project_id" {
  type = string
}

variable "dc_region" {
  type = string
}

variable "dc_zones" {
  type = list(string)
}

variable "dr_region" {
  type = string
}

variable "dr_zones" {
  type = list(string)
}

variable "dc_prod_app_subnet_id" {
  type = string
}

variable "dc_prod_hana_subnet_id" {
  type = string
}

variable "dc_nonprod_subnet_id" {
  type = string
}

variable "dr_prod_app_subnet_id" {
  type = string
}

variable "dr_prod_hana_subnet_id" {
  type = string
}

variable "prod_sap_sa_email" {
  type = string
}

variable "nonprod_sap_sa_email" {
  type = string
}

variable "os_images" {
  type = object({
    sles_for_sap_image = string
    windows_image      = string
  })
}

variable "sap_sizing" {
  type = object({
    addon_win_machine_type = string
    addon_win_boot_gb      = number
    addon_win_data_gb      = number

    dev_hana_machine_type = string
    dev_hana_boot_gb      = number
    dev_hana_data_gb      = number
    dev_hana_log_gb       = number
    dev_hana_shared_gb    = number
    dev_hana_usrsap_gb    = number
    dev_hana_backup_gb    = number

    qa_app_machine_type = string
    qa_app_boot_gb      = number
    qa_app_data_gb      = number

    prod_app_machine_type = string
    prod_app_boot_gb      = number
    prod_app1_data_gb     = number
    prod_app2_data_gb     = number

    prod_ascs_machine_type = string
    prod_ascs_boot_gb      = number
    prod_ascs_data_gb      = number

    prod_hana_machine_type = string
    prod_hana_boot_gb      = number
    prod_hana_data_gb      = number
    prod_hana_log_gb       = number
    prod_hana_shared_gb    = number
    prod_hana_usrsap_gb    = number
    prod_hana_disk_type    = string
  })
}

variable "enable_dc_hana_ha_node" {
  type = bool
}

variable "dr_app_pilot_light" {
  type = bool
}

variable "snapshot_retention_days" {
  type = number
}

variable "snapshot_start_time_utc" {
  type = string
}

variable "prod_labels" {
  type = map(string)
}

variable "dr_labels" {
  type = map(string)
}

variable "nonprod_labels" {
  type = map(string)
}
