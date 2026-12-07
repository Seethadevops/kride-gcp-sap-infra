output "untrust_vpc_id" {
  value = google_compute_network.untrust.id
}

output "workload_vpc_id" {
  value = google_compute_network.workload.id
}

output "hasync_vpc_id" {
  value = google_compute_network.hasync.id
}

output "mgmt_vpc_id" {
  value = google_compute_network.mgmt.id
}

output "dc_untrust_subnet_id" {
  value = google_compute_subnetwork.dc_untrust.id
}

output "dc_trust_subnet_id" {
  value = google_compute_subnetwork.dc_sap_prod_app.id
}

output "dc_hasync_subnet_id" {
  value = google_compute_subnetwork.dc_hasync.id
}

output "dc_mgmt_subnet_id" {
  value = google_compute_subnetwork.dc_mgmt.id
}

output "dc_sap_prod_app_subnet_id" {
  value = google_compute_subnetwork.dc_sap_prod_app.id
}

output "dc_sap_prod_hana_subnet_id" {
  value = google_compute_subnetwork.dc_sap_prod_hana.id
}

output "dc_sap_nonprod_subnet_id" {
  value = google_compute_subnetwork.dc_sap_nonprod.id
}

output "dr_untrust_subnet_id" {
  value = google_compute_subnetwork.dr_untrust.id
}

output "dr_trust_subnet_id" {
  value = google_compute_subnetwork.dr_sap_prod_app.id
}

output "dr_mgmt_subnet_id" {
  value = google_compute_subnetwork.dr_mgmt.id
}

output "dr_sap_prod_app_subnet_id" {
  value = google_compute_subnetwork.dr_sap_prod_app.id
}

output "dr_sap_prod_hana_subnet_id" {
  value = google_compute_subnetwork.dr_sap_prod_hana.id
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
