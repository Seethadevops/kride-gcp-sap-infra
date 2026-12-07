variable "prod_project_id" {
  type = string
}

variable "nonprod_project_id" {
  type = string
}

variable "dc_region" {
  type = string
}

variable "dr_region" {
  type = string
}

variable "network_cidrs" {
  type = object({
    dc_untrust_cidr       = string
    dc_mgmt_cidr          = string
    dc_hasync_cidr        = string
    dc_sap_prod_app_cidr  = string
    dc_sap_prod_hana_cidr = string
    dc_sap_nonprod_cidr   = string
    dr_untrust_cidr       = string
    dr_mgmt_cidr          = string
    dr_sap_prod_app_cidr  = string
    dr_sap_prod_hana_cidr = string
  })
}

variable "partner_interconnect_config" {
  type = object({
    enable_attachments          = bool
    admin_enabled               = bool
    dc_vlan_bandwidth           = string
    dr_vlan_bandwidth           = string
    dc_edge_availability_domain = string
    dr_edge_availability_domain = string
    dc_router_asn               = number
    dr_router_asn               = number
    customer_onprem_cidrs       = list(string)
  })
}

variable "enable_cloud_nat" {
  type = bool
}

variable "labels" {
  type = map(string)
}
