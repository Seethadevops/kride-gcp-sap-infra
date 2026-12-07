output "prod_project_id" {
  value = local.resolved_prod_project_id
}

output "nonprod_project_id" {
  value = local.resolved_nonprod_project_id
}

output "prod_sap_sa_email" {
  value = google_service_account.prod_sap.email
}

output "nonprod_sap_sa_email" {
  value = google_service_account.nonprod_sap.email
}

output "network_edge_sa_email" {
  value = google_service_account.network_edge.email
}
