variable "prod_project_id" {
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

variable "untrust_vpc_id" {
  type = string
}

variable "workload_vpc_id" {
  type = string
}

variable "hasync_vpc_id" {
  type = string
}

variable "mgmt_vpc_id" {
  type = string
}

variable "dc_untrust_subnet_id" {
  type = string
}

variable "dc_trust_subnet_id" {
  type = string
}

variable "dc_hasync_subnet_id" {
  type = string
}

variable "dc_mgmt_subnet_id" {
  type = string
}

variable "dr_untrust_subnet_id" {
  type = string
}

variable "dr_trust_subnet_id" {
  type = string
}

variable "dr_mgmt_subnet_id" {
  type = string
}

variable "dc_external_ips" {
  type = object({
    vip_ip  = string
    mgmt_ip = string
  })
}

variable "dr_external_ips" {
  type = object({
    vip_ip  = string
    mgmt_ip = string
  })
}

variable "fortigate_config" {
  type = object({
    machine_type         = string
    license_model        = string
    image_project        = string
    image_family_or_name = string
    boot_disk_size_gb    = number
    log_disk_size_gb     = number
    admin_allowed_cidrs  = list(string)
    enable_dr_fortigate  = bool
  })
}

variable "cloud_armor_config" {
  type = object({
    enable_policy           = bool
    enable_adaptive_ddos    = bool
    network_ddos_protection = bool
    rate_limit_rpm          = number
  })
}

variable "service_account_email" {
  type = string
}

variable "labels" {
  type = map(string)
}
