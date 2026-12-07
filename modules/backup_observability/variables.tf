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

variable "prod_sap_sa_email" {
  type = string
}

variable "nonprod_sap_sa_email" {
  type = string
}

variable "backup_config" {
  type = object({
    dc_bucket_name          = string
    dr_bucket_name          = string
    storage_class           = string
    retention_days          = number
    snapshot_retention_days = number
    snapshot_start_time_utc = string
  })
}

variable "observability_config" {
  type = object({
    alert_notification_emails = list(string)
    enable_siem_pubsub_sink   = bool
    siem_log_filter           = string
  })
}

variable "prod_labels" {
  type = map(string)
}

variable "dr_labels" {
  type = map(string)
}
