output "fortigate_endpoints" {
  value = {
    dc_vip_ip          = var.dc_external_ips.vip_ip
    dc_mgmt_ip         = var.dc_external_ips.mgmt_ip
    dc_internal_ilb_ip = google_compute_forwarding_rule.dc_fgt_int_fr.ip_address
    dr_vip_ip          = var.dr_external_ips.vip_ip
    dr_mgmt_ip         = var.dr_external_ips.mgmt_ip
    dc_fgt_instances   = { for k, v in google_compute_instance.dc_fortigate : k => v.self_link }
    dr_fgt_instance    = var.fortigate_config.enable_dr_fortigate ? google_compute_instance.dr_fortigate[0].self_link : null
  }
}
