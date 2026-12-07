locals {
  resolved_prod_project_id    = var.create_projects ? module.prod_project[0].project_id : var.prod_project_id
  resolved_nonprod_project_id = var.create_projects ? module.nonprod_project[0].project_id : var.nonprod_project_id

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

  org_policy_projects = var.enable_org_policies ? toset([
    local.resolved_prod_project_id,
    local.resolved_nonprod_project_id
  ]) : toset([])
}

###############################################################################
# Google Verified Module: Project Factory (Optional Project Creation & Budgets)
###############################################################################

module "prod_project" {
  count   = var.create_projects ? 1 : 0
  source  = "terraform-google-modules/project-factory/google"
  version = "~> 18.0"

  name                           = "KRIDE SAP Prod & DR"
  project_id                     = var.prod_project_id
  random_project_id              = false
  org_id                         = var.folder_id == null ? var.organization_id : null
  folder_id                      = var.folder_id
  billing_account                = var.billing_account_id
  auto_create_network            = false
  enable_shared_vpc_host_project = true
  activate_apis                  = local.required_apis
  budget_amount                  = var.billing_budget_amounts.prod_monthly_usd
  budget_alert_spent_percents    = [0.5, 0.8, 1.0]
  labels                         = merge(var.labels, { environment = "prod-dr" })
}

module "nonprod_project" {
  count   = var.create_projects ? 1 : 0
  source  = "terraform-google-modules/project-factory/google"
  version = "~> 18.0"

  name                        = "KRIDE SAP Non-Prod"
  project_id                  = var.nonprod_project_id
  random_project_id           = false
  org_id                      = var.folder_id == null ? var.organization_id : null
  folder_id                   = var.folder_id
  billing_account             = var.billing_account_id
  auto_create_network         = false
  activate_apis               = local.required_apis
  budget_amount               = var.billing_budget_amounts.nonprod_monthly_usd
  budget_alert_spent_percents = [0.5, 0.8, 1.0]
  labels                      = merge(var.labels, { environment = "nonprod" })
}

# When projects already exist (create_projects = false), enable APIs via project_services submodule
module "prod_project_services" {
  count   = var.create_projects ? 0 : 1
  source  = "terraform-google-modules/project-factory/google//modules/project_services"
  version = "~> 18.0"

  project_id                  = var.prod_project_id
  activate_apis               = local.required_apis
  disable_services_on_destroy = false
}

module "nonprod_project_services" {
  count   = var.create_projects ? 0 : 1
  source  = "terraform-google-modules/project-factory/google//modules/project_services"
  version = "~> 18.0"

  project_id                  = var.nonprod_project_id
  activate_apis               = local.required_apis
  disable_services_on_destroy = false
}

# Billing budgets for pre-existing projects (project-factory creates them automatically when create_projects = true)
resource "google_billing_budget" "prod_budget" {
  count           = var.create_projects ? 0 : 1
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

  depends_on = [module.prod_project_services]
}

resource "google_billing_budget" "nonprod_budget" {
  count           = var.create_projects ? 0 : 1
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

  depends_on = [module.nonprod_project_services]
}

###############################################################################
# Google Verified Module: Org Policy (India-Only Data Residency & Shielded VMs)
###############################################################################

module "org_policy_india_locations" {
  for_each = local.org_policy_projects
  source   = "terraform-google-modules/org-policy/google"
  version  = "~> 7.0"

  policy_for        = "project"
  project_id        = each.value
  constraint        = "constraints/gcp.resourceLocations"
  policy_type       = "list"
  allow             = ["in:asia-south1-locations", "in:asia-south2-locations"]
  allow_list_length = 2

  depends_on = [module.prod_project_services, module.nonprod_project_services]
}

module "org_policy_shielded_vm" {
  for_each = local.org_policy_projects
  source   = "terraform-google-modules/org-policy/google"
  version  = "~> 7.0"

  policy_for  = "project"
  project_id  = each.value
  constraint  = "constraints/compute.requireShieldedVm"
  policy_type = "boolean"
  enforce     = true

  depends_on = [module.prod_project_services, module.nonprod_project_services]
}

###############################################################################
# Google Verified Module: Service Accounts (Least-Privilege)
###############################################################################

module "prod_service_accounts" {
  source  = "terraform-google-modules/service-accounts/google"
  version = "~> 4.5"

  project_id   = local.resolved_prod_project_id
  names        = ["sa-kride-sap-prod", "sa-kride-net-edge"]
  display_name = "KRIDE SAP Prod & Network Edge Service Accounts"
  project_roles = [
    "${local.resolved_prod_project_id}=>roles/monitoring.metricWriter",
    "${local.resolved_prod_project_id}=>roles/logging.logWriter",
    "${local.resolved_prod_project_id}=>roles/compute.viewer"
  ]

  depends_on = [module.prod_project_services]
}

module "nonprod_service_accounts" {
  source  = "terraform-google-modules/service-accounts/google"
  version = "~> 4.5"

  project_id   = local.resolved_nonprod_project_id
  names        = ["sa-kride-sap-nonprod"]
  display_name = "KRIDE SAP Non-Prod VM Service Account"
  project_roles = [
    "${local.resolved_nonprod_project_id}=>roles/monitoring.metricWriter",
    "${local.resolved_nonprod_project_id}=>roles/logging.logWriter",
    "${local.resolved_nonprod_project_id}=>roles/compute.viewer"
  ]

  depends_on = [module.nonprod_project_services]
}

###############################################################################
# Google Verified Module: Projects IAM (Human / Operational Groups)
###############################################################################

module "projects_iam" {
  source  = "terraform-google-modules/iam/google//modules/projects_iam"
  version = "~> 8.0"

  projects = [local.resolved_prod_project_id, local.resolved_nonprod_project_id]
  mode     = "additive"

  bindings = {
    "roles/compute.admin"              = ["group:${var.iam_groups.infra_admin_group}"]
    "roles/compute.networkAdmin"       = ["group:${var.iam_groups.infra_admin_group}"]
    "roles/compute.securityAdmin"      = ["group:${var.iam_groups.infra_admin_group}"]
    "roles/compute.osAdminLogin"       = ["group:${var.iam_groups.infra_admin_group}"]
    "roles/monitoring.editor"          = ["group:${var.iam_groups.infra_admin_group}"]
    "roles/compute.instanceAdmin.v1"   = ["group:${var.iam_groups.sap_basis_group}"]
    "roles/compute.osLogin"            = ["group:${var.iam_groups.sap_basis_group}"]
    "roles/monitoring.viewer"          = ["group:${var.iam_groups.sap_basis_group}"]
    "roles/logging.viewer"             = ["group:${var.iam_groups.infra_admin_group}", "group:${var.iam_groups.sap_basis_group}"]
    "roles/iap.tunnelResourceAccessor" = ["group:${var.iam_groups.infra_admin_group}", "group:${var.iam_groups.sap_basis_group}"]
    "roles/viewer"                     = ["group:${var.iam_groups.readonly_group}"]
  }

  depends_on = [module.prod_project_services, module.nonprod_project_services]
}
