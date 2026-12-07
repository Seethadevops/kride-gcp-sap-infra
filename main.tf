module "governance" {
  source = "./modules/governance"

  organization_id        = var.organization_id
  folder_id              = var.folder_id
  billing_account_id     = var.billing_account_id
  create_projects        = var.create_projects
  prod_project_id        = var.prod_project_id
  nonprod_project_id     = var.nonprod_project_id
  enable_org_policies    = var.enable_org_policies
  billing_budget_amounts = var.billing_budget_amounts
  iam_groups             = var.iam_groups
  labels                 = local.base_labels
}

module "network" {
  source = "./modules/network"

  prod_project_id             = module.governance.prod_project_id
  nonprod_project_id          = module.governance.nonprod_project_id
  dc_region                   = var.dc_region
  dr_region                   = var.dr_region
  network_cidrs               = var.network_cidrs
  partner_interconnect_config = var.partner_interconnect_config
  enable_cloud_nat            = var.enable_cloud_nat
  labels                      = local.base_labels

  depends_on = [module.governance]
}

module "security_edge" {
  source = "./modules/security_edge"

  prod_project_id       = module.governance.prod_project_id
  dc_region             = var.dc_region
  dc_zones              = var.dc_zones
  dr_region             = var.dr_region
  dr_zones              = var.dr_zones
  untrust_vpc_id        = module.network.untrust_vpc_id
  workload_vpc_id       = module.network.workload_vpc_id
  hasync_vpc_id         = module.network.hasync_vpc_id
  mgmt_vpc_id           = module.network.mgmt_vpc_id
  dc_untrust_subnet_id  = module.network.dc_untrust_subnet_id
  dc_trust_subnet_id    = module.network.dc_trust_subnet_id
  dc_hasync_subnet_id   = module.network.dc_hasync_subnet_id
  dc_mgmt_subnet_id     = module.network.dc_mgmt_subnet_id
  dr_untrust_subnet_id  = module.network.dr_untrust_subnet_id
  dr_trust_subnet_id    = module.network.dr_trust_subnet_id
  dr_mgmt_subnet_id     = module.network.dr_mgmt_subnet_id
  dc_external_ips       = module.network.dc_external_ips
  dr_external_ips       = module.network.dr_external_ips
  fortigate_config      = var.fortigate_config
  cloud_armor_config    = var.cloud_armor_config
  service_account_email = module.governance.network_edge_sa_email
  labels                = local.prod_labels

  depends_on = [module.network]
}

module "sap_landscape" {
  source = "./modules/sap_landscape"

  prod_project_id         = module.governance.prod_project_id
  nonprod_project_id      = module.governance.nonprod_project_id
  dc_region               = var.dc_region
  dc_zones                = var.dc_zones
  dr_region               = var.dr_region
  dr_zones                = var.dr_zones
  dc_prod_app_subnet_id   = module.network.dc_sap_prod_app_subnet_id
  dc_prod_hana_subnet_id  = module.network.dc_sap_prod_hana_subnet_id
  dc_nonprod_subnet_id    = module.network.dc_sap_nonprod_subnet_id
  dr_prod_app_subnet_id   = module.network.dr_sap_prod_app_subnet_id
  dr_prod_hana_subnet_id  = module.network.dr_sap_prod_hana_subnet_id
  prod_sap_sa_email       = module.governance.prod_sap_sa_email
  nonprod_sap_sa_email    = module.governance.nonprod_sap_sa_email
  os_images               = var.os_images
  sap_sizing              = var.sap_sizing
  enable_dc_hana_ha_node  = var.enable_dc_hana_ha_node
  dr_app_pilot_light      = var.dr_app_pilot_light
  snapshot_retention_days = var.backup_config.snapshot_retention_days
  snapshot_start_time_utc = var.backup_config.snapshot_start_time_utc
  prod_labels             = local.prod_labels
  dr_labels               = local.dr_labels
  nonprod_labels          = local.nonprod_labels

  depends_on = [module.network]
}

module "backup_observability" {
  source = "./modules/backup_observability"

  prod_project_id      = module.governance.prod_project_id
  nonprod_project_id   = module.governance.nonprod_project_id
  dc_region            = var.dc_region
  dr_region            = var.dr_region
  prod_sap_sa_email    = module.governance.prod_sap_sa_email
  nonprod_sap_sa_email = module.governance.nonprod_sap_sa_email
  backup_config        = var.backup_config
  observability_config = var.observability_config
  prod_labels          = local.prod_labels
  dr_labels            = local.dr_labels

  depends_on = [module.governance]
}
