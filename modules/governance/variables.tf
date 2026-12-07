variable "organization_id" {
  type = string
}

variable "folder_id" {
  type    = string
  default = null
}

variable "billing_account_id" {
  type = string
}

variable "create_projects" {
  type = bool
}

variable "prod_project_id" {
  type = string
}

variable "nonprod_project_id" {
  type = string
}

variable "enable_org_policies" {
  type = bool
}

variable "billing_budget_amounts" {
  type = object({
    prod_monthly_usd    = number
    nonprod_monthly_usd = number
  })
}

variable "iam_groups" {
  type = object({
    sap_basis_group   = string
    infra_admin_group = string
    readonly_group    = string
  })
}

variable "labels" {
  type = map(string)
}
