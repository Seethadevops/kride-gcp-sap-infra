locals {
  resolved_prod_project_id    = var.create_projects ? google_project.prod[0].project_id : var.prod_project_id
  resolved_nonprod_project_id = var.create_projects ? google_project.nonprod[0].project_id : var.nonprod_project_id

  required_apis = [
    "compute.googleapis.com",
    "servicenetworking.googleapis.com",
    "iap.googleapis.com",
    "storage.googleapis.com",
    "monitoring.googleapis.com",
    "logging.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "networksecurity.googleapis.com",
    "billingbudgets.googleapis.com",
    "orgpolicy.googleapis.com"
  ]

  project_api_pairs = flatten([
    for p in [local.resolved_prod_project_id, local.resolved_nonprod_project_id] : [
      for api in local.required_apis : {
        key     = "${p}-${api}"
        project = p
        api     = api
      }
    ]
  ])

  org_policy_projects = var.enable_org_policies ? toset([
    local.resolved_prod_project_id,
    local.resolved_nonprod_project_id
  ]) : toset([])
}

resource "google_project" "prod" {
  count           = var.create_projects ? 1 : 0
  name            = "KRIDE SAP Prod & DR"
  project_id      = var.prod_project_id
  org_id          = var.folder_id == null ? var.organization_id : null
  folder_id       = var.folder_id
  billing_account = var.billing_account_id
  labels          = merge(var.labels, { environment = "prod-dr" })

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_project" "nonprod" {
  count           = var.create_projects ? 1 : 0
  name            = "KRIDE SAP Non-Prod"
  project_id      = var.nonprod_project_id
  org_id          = var.folder_id == null ? var.organization_id : null
  folder_id       = var.folder_id
  billing_account = var.billing_account_id
  labels          = merge(var.labels, { environment = "nonprod" })

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_project_service" "apis" {
  for_each = { for item in local.project_api_pairs : item.key => item }

  project            = each.value.project
  service            = each.value.api
  disable_on_destroy = false
}

# Restrict all resource locations to India regions (asia-south1 Mumbai, asia-south2 Delhi)
resource "google_org_policy_policy" "india_only_locations" {
  for_each = local.org_policy_projects

  name   = "projects/${each.value}/policies/gcp.resourceLocations"
  parent = "projects/${each.value}"

  spec {
    rules {
      values {
        allowed_values = [
          "in:asia-south1-locations",
          "in:asia-south2-locations"
        ]
      }
    }
  }

  depends_on = [google_project_service.apis]
}

resource "google_org_policy_policy" "require_shielded_vm" {
  for_each = local.org_policy_projects

  name   = "projects/${each.value}/policies/compute.requireShieldedVm"
  parent = "projects/${each.value}"

  spec {
    rules {
      enforce = "TRUE"
    }
  }

  depends_on = [google_project_service.apis]
}

###############################################################################
# Least-Privilege Service Accounts
###############################################################################

resource "google_service_account" "prod_sap" {
  project      = local.resolved_prod_project_id
  account_id   = "sa-kride-sap-prod"
  display_name = "KRIDE SAP Production & DR VM Service Account"
  depends_on   = [google_project_service.apis]
}

resource "google_service_account" "nonprod_sap" {
  project      = local.resolved_nonprod_project_id
  account_id   = "sa-kride-sap-nonprod"
  display_name = "KRIDE SAP Non-Prod VM Service Account"
  depends_on   = [google_project_service.apis]
}

resource "google_service_account" "network_edge" {
  project      = local.resolved_prod_project_id
  account_id   = "sa-kride-net-edge"
  display_name = "KRIDE FortiGate-VM Network Edge Service Account"
  depends_on   = [google_project_service.apis]
}

# Monitoring, Logging, and SAP Agent / Pacemaker read permissions
resource "google_project_iam_member" "prod_sap_sa_roles" {
  for_each = toset([
    "roles/monitoring.metricWriter",
    "roles/logging.logWriter",
    "roles/compute.viewer"
  ])

  project = local.resolved_prod_project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.prod_sap.email}"
}

resource "google_project_iam_member" "nonprod_sap_sa_roles" {
  for_each = toset([
    "roles/monitoring.metricWriter",
    "roles/logging.logWriter",
    "roles/compute.viewer"
  ])

  project = local.resolved_nonprod_project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.nonprod_sap.email}"
}

resource "google_project_iam_member" "network_edge_sa_roles" {
  for_each = toset([
    "roles/monitoring.metricWriter",
    "roles/logging.logWriter",
    "roles/compute.networkViewer"
  ])

  project = local.resolved_prod_project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.network_edge.email}"
}

###############################################################################
# Human / Team IAM Bindings (IAP + OS Login + Operational Roles)
###############################################################################

resource "google_project_iam_member" "infra_admin_prod" {
  for_each = toset([
    "roles/compute.admin",
    "roles/compute.networkAdmin",
    "roles/compute.securityAdmin",
    "roles/iap.tunnelResourceAccessor",
    "roles/compute.osAdminLogin",
    "roles/monitoring.editor",
    "roles/logging.viewer"
  ])

  project = local.resolved_prod_project_id
  role    = each.value
  member  = "group:${var.iam_groups.infra_admin_group}"
}

resource "google_project_iam_member" "infra_admin_nonprod" {
  for_each = toset([
    "roles/compute.admin",
    "roles/compute.networkAdmin",
    "roles/compute.securityAdmin",
    "roles/iap.tunnelResourceAccessor",
    "roles/compute.osAdminLogin",
    "roles/monitoring.editor",
    "roles/logging.viewer"
  ])

  project = local.resolved_nonprod_project_id
  role    = each.value
  member  = "group:${var.iam_groups.infra_admin_group}"
}

resource "google_project_iam_member" "sap_basis_prod" {
  for_each = toset([
    "roles/compute.instanceAdmin.v1",
    "roles/iap.tunnelResourceAccessor",
    "roles/compute.osLogin",
    "roles/monitoring.viewer",
    "roles/logging.viewer"
  ])

  project = local.resolved_prod_project_id
  role    = each.value
  member  = "group:${var.iam_groups.sap_basis_group}"
}

resource "google_project_iam_member" "sap_basis_nonprod" {
  for_each = toset([
    "roles/compute.instanceAdmin.v1",
    "roles/iap.tunnelResourceAccessor",
    "roles/compute.osLogin",
    "roles/monitoring.viewer",
    "roles/logging.viewer"
  ])

  project = local.resolved_nonprod_project_id
  role    = each.value
  member  = "group:${var.iam_groups.sap_basis_group}"
}

resource "google_project_iam_member" "readonly_prod" {
  project = local.resolved_prod_project_id
  role    = "roles/viewer"
  member  = "group:${var.iam_groups.readonly_group}"
}

resource "google_project_iam_member" "readonly_nonprod" {
  project = local.resolved_nonprod_project_id
  role    = "roles/viewer"
  member  = "group:${var.iam_groups.readonly_group}"
}

###############################################################################
# Billing Budgets & Threshold Alerts
###############################################################################

resource "google_billing_budget" "prod_budget" {
  billing_account = var.billing_account_id
  display_name    = "KRIDE SAP Prod-DR Monthly Budget"

  budget_filter {
    projects = ["projects/${local.resolved_prod_project_id}"]
  }

  amount {
    specified_amount {
      currency_code = "USD"
      units         = tostring(var.billing_budget_amounts.prod_monthly_usd)
    }
  }

  threshold_rules {
    threshold_percent = 0.5
  }
  threshold_rules {
    threshold_percent = 0.8
  }
  threshold_rules {
    threshold_percent = 1.0
  }

  depends_on = [google_project_service.apis]
}

resource "google_billing_budget" "nonprod_budget" {
  billing_account = var.billing_account_id
  display_name    = "KRIDE SAP Non-Prod Monthly Budget"

  budget_filter {
    projects = ["projects/${local.resolved_nonprod_project_id}"]
  }

  amount {
    specified_amount {
      currency_code = "USD"
      units         = tostring(var.billing_budget_amounts.nonprod_monthly_usd)
    }
  }

  threshold_rules {
    threshold_percent = 0.5
  }
  threshold_rules {
    threshold_percent = 0.8
  }
  threshold_rules {
    threshold_percent = 1.0
  }

  depends_on = [google_project_service.apis]
}
