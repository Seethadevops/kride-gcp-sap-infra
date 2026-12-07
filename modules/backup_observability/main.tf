###############################################################################
# SAP HANA Backint Cloud Storage Buckets (DC Mumbai & DR Delhi)
###############################################################################

resource "google_storage_bucket" "dc_backint" {
  project                     = var.prod_project_id
  name                        = var.backup_config.dc_bucket_name
  location                    = var.dc_region
  storage_class               = var.backup_config.storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = merge(var.prod_labels, { purpose = "sap-hana-backint" })

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = var.backup_config.retention_days
    }
    action {
      type = "Delete"
    }
  }
}

resource "google_storage_bucket" "dr_backint" {
  project                     = var.prod_project_id
  name                        = var.backup_config.dr_bucket_name
  location                    = var.dr_region
  storage_class               = var.backup_config.storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = merge(var.dr_labels, { purpose = "sap-hana-backint-dr" })

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = var.backup_config.retention_days
    }
    action {
      type = "Delete"
    }
  }
}

resource "google_storage_bucket_iam_member" "prod_dc_backint_access" {
  bucket = google_storage_bucket.dc_backint.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.prod_sap_sa_email}"
}

resource "google_storage_bucket_iam_member" "nonprod_dc_backint_access" {
  bucket = google_storage_bucket.dc_backint.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.nonprod_sap_sa_email}"
}

resource "google_storage_bucket_iam_member" "prod_dr_backint_access" {
  bucket = google_storage_bucket.dr_backint.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.prod_sap_sa_email}"
}

###############################################################################
# Cloud Monitoring Notification Channels & Baseline Infra Alerts
###############################################################################

resource "google_monitoring_notification_channel" "email" {
  for_each = toset(var.observability_config.alert_notification_emails)

  project      = var.prod_project_id
  display_name = "KRIDE Alert Email (${each.value})"
  type         = "email"
  labels = {
    email_address = each.value
  }
}

resource "google_monitoring_alert_policy" "vm_high_cpu" {
  project      = var.prod_project_id
  display_name = "KRIDE SAP Prod/DR - High CPU Utilization (>85%)"
  combiner     = "OR"

  conditions {
    display_name = "GCE VM CPU > 85% for 10m"
    condition_threshold {
      filter          = "resource.type = \"gce_instance\" AND metric.type = \"compute.googleapis.com/instance/cpu/utilization\""
      duration        = "600s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0.85

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = [for ch in google_monitoring_notification_channel.email : ch.id]
}

resource "google_monitoring_alert_policy" "vm_uptime_check" {
  project      = var.prod_project_id
  display_name = "KRIDE SAP Prod/DR - VM Uptime Absent"
  combiner     = "OR"

  conditions {
    display_name = "GCE VM uptime metric absent for 5m"
    condition_absent {
      filter   = "resource.type = \"gce_instance\" AND metric.type = \"compute.googleapis.com/instance/uptime\""
      duration = "300s"
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [for ch in google_monitoring_notification_channel.email : ch.id]
}

###############################################################################
# Optional SIEM Integration Sink (Audit Logs + VPC Flow Logs -> Pub/Sub)
###############################################################################

resource "google_pubsub_topic" "siem_logs" {
  count   = var.observability_config.enable_siem_pubsub_sink ? 1 : 0
  project = var.prod_project_id
  name    = "top-kride-siem-security-logs"
  labels  = var.prod_labels
}

resource "google_logging_project_sink" "siem_sink" {
  count                  = var.observability_config.enable_siem_pubsub_sink ? 1 : 0
  project                = var.prod_project_id
  name                   = "sink-kride-to-siem"
  destination            = "pubsub.googleapis.com/${google_pubsub_topic.siem_logs[0].id}"
  filter                 = var.observability_config.siem_log_filter
  unique_writer_identity = true
}

resource "google_pubsub_topic_iam_member" "siem_sink_publisher" {
  count   = var.observability_config.enable_siem_pubsub_sink ? 1 : 0
  project = var.prod_project_id
  topic   = google_pubsub_topic.siem_logs[0].name
  role    = "roles/pubsub.publisher"
  member  = google_logging_project_sink.siem_sink[0].writer_identity
}
