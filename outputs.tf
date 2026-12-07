output "prod_project_id" {
  description = "Production & DR GCP Project ID."
  value       = module.governance.prod_project_id
}

output "nonprod_project_id" {
  description = "Non-Production GCP Project ID."
  value       = module.governance.nonprod_project_id
}

output "partner_interconnect_pairing_keys" {
  description = "Pairing keys to share with KRIDE's MPLS provider for Mumbai and Delhi 50 Mbps VLAN attachments."
  value       = module.network.partner_interconnect_pairing_keys
}

output "static_external_ips" {
  description = "Reserved static IPv4 addresses (2 DC in asia-south1, 2 DR in asia-south2)."
  value = {
    dc = module.network.dc_external_ips
    dr = module.network.dr_external_ips
  }
}

output "fortigate_endpoints" {
  description = "FortiGate-VM management and load balancer VIP details."
  value       = module.security_edge.fortigate_endpoints
}

output "sap_vm_inventory" {
  description = "Private IP addresses and self-links of provisioned SAP Compute Engine instances."
  value       = module.sap_landscape.vm_inventory
}

output "backint_backup_buckets" {
  description = "GCS buckets for SAP HANA Backint backups in Mumbai (DC) and Delhi (DR)."
  value       = module.backup_observability.backup_buckets
}

output "service_accounts" {
  description = "Least-privilege service accounts created for SAP workloads and firewall edge."
  value = {
    prod_sap     = module.governance.prod_sap_sa_email
    nonprod_sap  = module.governance.nonprod_sap_sa_email
    network_edge = module.governance.network_edge_sa_email
  }
}
