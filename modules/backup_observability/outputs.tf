output "backup_buckets" {
  value = {
    dc_mumbai = google_storage_bucket.dc_backint.url
    dr_delhi  = google_storage_bucket.dr_backint.url
  }
}

output "siem_pubsub_topic" {
  value = var.observability_config.enable_siem_pubsub_sink ? google_pubsub_topic.siem_logs[0].id : null
}
