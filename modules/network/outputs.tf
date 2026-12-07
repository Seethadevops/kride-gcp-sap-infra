output "untrust_vpc_id" {
  value = module.vpc_untrust.network_id
}

output "workload_vpc_id" {
  value = module.vpc_workload.network_id
}

output "hasync_vpc_id" {
  value = module.vpc_hasync.network_id
}

output "mgmt_vpc_id" {
  value = module.vpc_mgmt.network_id
}

output "dc_untrust_subnet_id" {
  value = module.vpc_untrust.subnets["${var.dc_region}/snet-dc-untrust"].id
}

output "dc_trust_subnet_id" {
  value = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-prod-app"].id
}

output "dc_hasync_subnet_id" {
  value = module.vpc_hasync.subnets["${var.dc_region}/snet-dc-hasync"].id
}

output "dc_mgmt_subnet_id" {
  value = module.vpc_mgmt.subnets["${var.dc_region}/snet-dc-mgmt"].id
}

output "dc_sap_prod_app_subnet_id" {
  value = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-prod-app"].id
}

output "dc_sap_prod_hana_subnet_id" {
  value = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-prod-hana"].id
}

output "dc_sap_nonprod_subnet_id" {
  value = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-nonprod"].id
}

output "dr_untrust_subnet_id" {
  value = module.vpc_untrust.subnets["${var.dr_region}/snet-dr-untrust"].id
}

output "dr_trust_subnet_id" {
  value = module.vpc_workload.subnets["${var.dr_region}/snet-dr-sap-prod-app"].id
}

output "dr_mgmt_subnet_id" {
  value = module.vpc_mgmt.subnets["${var.dr_region}/snet-dr-mgmt"].id
}

output "dr_sap_prod_app_subnet_id" {
  value = module.vpc_workload.subnets["${var.dr_region}/snet-dr-sap-prod-app"].id
}

output "dr_sap_prod_hana_subnet_id" {
  value = module.vpc_workload.subnets["${var.dr_region}/snet-dr-sap-prod-hana"].id
}

output "dc_external_ips" {
  value = {
    vip_ip  = google_compute_address.dc_ext_ip_1.address
    mgmt_ip = google_compute_address.dc_ext_ip_2.address
  }
}

output "dr_external_ips" {
  value = {
    vip_ip  = google_compute_address.dr_ext_ip_1.address
    mgmt_ip = google_compute_address.dr_ext_ip_2.address
  }
}

output "partner_interconnect_pairing_keys" {
  value = {
    dc_mumbai = var.partner_interconnect_config.enable_attachments ? google_compute_interconnect_attachment.dc_partner[0].pairing_key : null
    dr_delhi  = var.partner_interconnect_config.enable_attachments ? google_compute_interconnect_attachment.dr_partner[0].pairing_key : null
  }
}
