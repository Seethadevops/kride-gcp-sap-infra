output "prod_project_id" {
  value = local.resolved_prod_project_id
}

output "nonprod_project_id" {
  value = local.resolved_nonprod_project_id
}

output "prod_sap_sa_email" {
  value = module.prod_service_accounts.emails["sa-kride-sap-prod"]
}

output "nonprod_sap_sa_email" {
  value = module.nonprod_service_accounts.emails["sa-kride-sap-nonprod"]
}

output "network_edge_sa_email" {
  value = module.prod_service_accounts.emails["sa-kride-net-edge"]
}
