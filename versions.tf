terraform {
  required_version = ">= 1.6.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 6.0"
    }
  }

  # Uncomment and configure before production onboarding once the state GCS bucket is created.
  # backend "gcs" {
  #   bucket = "PENDING_TF_STATE_BUCKET" # e.g., "bkt-kride-gcp-tfstate-prod"
  #   prefix = "kride-sap-infra/state"
  # }
}
