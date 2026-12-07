output "backup_buckets" {
  value = {
    dc_mumbai = module.dc_backint_bucket.bucket.url
    dr_delhi  = module.dr_backint_bucket.bucket.url
  }
}

output "siem_pubsub_topic" {
  value = var.observability_config.enable_siem_pubsub_sink ? google_pubsub_topic.siem_logs[0].id : null
}
