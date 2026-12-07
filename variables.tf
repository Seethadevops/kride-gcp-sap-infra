###############################################################################
# Organization, Projects & Governance Variables
###############################################################################

variable "organization_id" {
  description = "KRIDE GCP Organization ID (numeric). Required when create_projects or org policies are enabled."
  type        = string
}

variable "folder_id" {
  description = "Optional GCP Folder ID under which KRIDE SAP projects are created. Leave null to create directly under organization_id."
  type        = string
  default     = null
}

variable "billing_account_id" {
  description = "KRIDE GCP Billing Account ID (format: XXXXXX-XXXXXX-XXXXXX)."
  type        = string
}

variable "create_projects" {
  description = "Set true to create prod/DR and non-prod GCP projects via Terraform; false to use existing project IDs."
  type        = bool
  default     = false
}

variable "prod_project_id" {
  description = "GCP Project ID for Production (DC) and Disaster Recovery (DR) workloads (also acts as Shared VPC Host)."
  type        = string
}

variable "nonprod_project_id" {
  description = "GCP Project ID for Non-Production (Dev, QA, Windows Add-on) workloads (Shared VPC Service Project)."
  type        = string
}

variable "enable_org_policies" {
  description = "Apply India-only resource location restriction and baseline compute org policies."
  type        = bool
  default     = true
}

variable "billing_budget_amounts" {
  description = "Monthly billing budget amounts in USD per project (aligned to SOW PAYG / 1Yr CUD / 3Yr CUD estimates)."
  type = object({
    prod_monthly_usd    = number
    nonprod_monthly_usd = number
  })
  default = {
    prod_monthly_usd    = 11000
    nonprod_monthly_usd = 3500
  }
}

variable "iam_groups" {
  description = "Customer-managed Google Cloud / Cloud Identity groups for least-privilege access."
  type = object({
    sap_basis_group   = string
    infra_admin_group = string
    readonly_group    = string
  })
}

variable "common_labels" {
  description = "Mandatory resource labels applied across all KRIDE GCP infrastructure."
  type        = map(string)
  default = {
    customer    = "kride"
    workload    = "sap-hana"
    managed_by  = "terraform"
    cost_center = "PENDING_COST_CENTER"
    owner       = "PENDING_OWNER_TAG"
  }
}

###############################################################################
# Region & Availability Zone Variables (India Data Residency)
###############################################################################

variable "dc_region" {
  description = "Primary DC GCP region."
  type        = string
  default     = "asia-south1"

  validation {
    condition     = contains(["asia-south1", "asia-south2"], var.dc_region)
    error_message = "KRIDE data residency requires India regions only (asia-south1 or asia-south2)."
  }
}

variable "dc_zones" {
  description = "Primary and secondary zones in DC region (asia-south1)."
  type        = list(string)
  default     = ["asia-south1-a", "asia-south1-b"]
}

variable "dr_region" {
  description = "Disaster Recovery GCP region."
  type        = string
  default     = "asia-south2"

  validation {
    condition     = contains(["asia-south1", "asia-south2"], var.dr_region)
    error_message = "KRIDE data residency requires India regions only (asia-south1 or asia-south2)."
  }
}

variable "dr_zones" {
  description = "Primary and secondary zones in DR region (asia-south2)."
  type        = list(string)
  default     = ["asia-south2-a", "asia-south2-b"]
}

###############################################################################
# Networking & Hybrid Connectivity Variables
###############################################################################

variable "network_cidrs" {
  description = "IPv4 CIDR blocks for DC (Mumbai) and DR (Delhi) segmented VPCs. Replace PENDING values after IP plan sign-off."
  type = object({
    dc_untrust_cidr       = string
    dc_mgmt_cidr          = string
    dc_hasync_cidr        = string
    dc_sap_prod_app_cidr  = string
    dc_sap_prod_hana_cidr = string
    dc_sap_nonprod_cidr   = string
    dr_untrust_cidr       = string
    dr_mgmt_cidr          = string
    dr_sap_prod_app_cidr  = string
    dr_sap_prod_hana_cidr = string
  })
}

variable "partner_interconnect_config" {
  description = "Partner Interconnect 50 Mbps VLAN attachment configuration for MPLS connectivity at DC and DR."
  type = object({
    enable_attachments          = bool
    admin_enabled               = bool
    dc_vlan_bandwidth           = string
    dr_vlan_bandwidth           = string
    dc_edge_availability_domain = string
    dr_edge_availability_domain = string
    dc_router_asn               = number
    dr_router_asn               = number
    customer_onprem_cidrs       = list(string)
  })
  default = {
    enable_attachments          = true
    admin_enabled               = false # Set true once MPLS provider activates pairing keys
    dc_vlan_bandwidth           = "BPS_50M"
    dr_vlan_bandwidth           = "BPS_50M"
    dc_edge_availability_domain = "AVAILABILITY_DOMAIN_1"
    dr_edge_availability_domain = "AVAILABILITY_DOMAIN_1"
    dc_router_asn               = 16550
    dr_router_asn               = 16550
    customer_onprem_cidrs       = ["10.0.0.0/8"] # Replace with KRIDE MPLS LAN CIDRs
  }
}

variable "enable_cloud_nat" {
  description = "Deploy Cloud NAT on workload VPCs for outbound patching if egress is not routed solely via FortiGate."
  type        = bool
  default     = false
}

###############################################################################
# Security Edge (FortiGate-VM & Cloud Armor) Variables
###############################################################################

variable "fortigate_config" {
  description = "FortiGate-VM configuration for DC (HA pair) and DR (single instance). Confirm PAYG vs BYOL Marketplace SKU."
  type = object({
    machine_type         = string
    license_model        = string # "PAYG" or "BYOL"
    image_project        = string
    image_family_or_name = string
    boot_disk_size_gb    = number
    log_disk_size_gb     = number
    admin_allowed_cidrs  = list(string)
    enable_dr_fortigate  = bool
  })
  default = {
    machine_type         = "n2-standard-4"
    license_model        = "PENDING_PAYG_OR_BYOL"
    image_project        = "fortigcp-project-001"
    image_family_or_name = "PENDING_FORTIGATE_IMAGE_SKU"
    boot_disk_size_gb    = 10
    log_disk_size_gb     = 30
    admin_allowed_cidrs  = ["35.235.240.0/20"] # IAP; add KRIDE corporate public IPs
    enable_dr_fortigate  = true
  }
}

variable "cloud_armor_config" {
  description = "Cloud Armor Enterprise DDoS protection settings. Confirm whether Regional External Passthrough NLB or App LB is used."
  type = object({
    enable_policy           = bool
    enable_adaptive_ddos    = bool
    network_ddos_protection = bool
    rate_limit_rpm          = number
  })
  default = {
    enable_policy           = true
    enable_adaptive_ddos    = true
    network_ddos_protection = true
    rate_limit_rpm          = 1000
  }
}

###############################################################################
# SAP Landscape Compute & Storage Variables (BOM + Pending Sizing Overrides)
###############################################################################

variable "os_images" {
  description = "GCP Compute Engine OS image self-links or family strings for SLES for SAP and Windows Server."
  type = object({
    sles_for_sap_image = string # e.g. "suse-sap-cloud/sles-15-sp5-sap"
    windows_image      = string # e.g. "windows-cloud/windows-2022" (confirm 2016 vs 2022)
  })
}

variable "enable_dc_hana_ha_node" {
  description = "Optional SOW feature: deploy a second SAP HANA node in DC secondary zone for local HA (not in baseline BOM)."
  type        = bool
  default     = false
}

variable "dr_app_pilot_light" {
  description = "If true, DR application/ASCS VMs are provisioned in TERMINATED state (pilot light) to save compute cost."
  type        = bool
  default     = false
}

variable "sap_sizing" {
  description = <<-EOT
    SAP VM machine types and disk sizing in GB.
    Baseline values reflect ESDS Annexure-1 and GCP BOM; PENDING items must be finalized after discovery & HCMT.
    NOTE: SLES boot disks default to 50 GB (BOM's 10 GB is insufficient for SLES for SAP OS + swap).
    NOTE: HANA /hana/data and /hana/log pd-ssd sizes must pass SAP HCMT I/O KPIs (400 MB/s read, 250 MB/s write).
  EOT
  type = object({
    # DC-01 Add-on Windows Server
    addon_win_machine_type = string
    addon_win_boot_gb      = number
    addon_win_data_gb      = number

    # DC-02 Dev SAP HANA
    dev_hana_machine_type = string
    dev_hana_boot_gb      = number
    dev_hana_data_gb      = number
    dev_hana_log_gb       = number
    dev_hana_shared_gb    = number
    dev_hana_usrsap_gb    = number
    dev_hana_backup_gb    = number

    # DC-03 QA App Server
    qa_app_machine_type = string
    qa_app_boot_gb      = number
    qa_app_data_gb      = number

    # DC-04 & DC-05 Prod App #1 & #2
    prod_app_machine_type = string
    prod_app_boot_gb      = number
    prod_app1_data_gb     = number
    prod_app2_data_gb     = number

    # DC-06 Prod App #3 / ASCS
    prod_ascs_machine_type = string
    prod_ascs_boot_gb      = number
    prod_ascs_data_gb      = number

    # DC-07 Prod SAP HANA (and DR-04 DR SAP HANA)
    prod_hana_machine_type = string
    prod_hana_boot_gb      = number
    prod_hana_data_gb      = number # pd-ssd
    prod_hana_log_gb       = number # pd-ssd
    prod_hana_shared_gb    = number # pd-balanced
    prod_hana_usrsap_gb    = number # pd-balanced
    prod_hana_disk_type    = string # "pd-ssd" or "hyperdisk-balanced"
  })
}

###############################################################################
# Backup & Observability Variables
###############################################################################

variable "backup_config" {
  description = "Cloud Storage Backint bucket and PD snapshot retention settings."
  type = object({
    dc_bucket_name          = string
    dr_bucket_name          = string
    storage_class           = string
    retention_days          = number
    snapshot_retention_days = number
    snapshot_start_time_utc = string
  })
  default = {
    dc_bucket_name          = "PENDING_DC_BACKINT_BUCKET_NAME"
    dr_bucket_name          = "PENDING_DR_BACKINT_BUCKET_NAME"
    storage_class           = "STANDARD"
    retention_days          = 30
    snapshot_retention_days = 14
    snapshot_start_time_utc = "19:30" # 01:00 IST
  }
}

variable "observability_config" {
  description = "Monitoring alerts and optional SIEM Pub/Sub log sink settings."
  type = object({
    alert_notification_emails = list(string)
    enable_siem_pubsub_sink   = bool
    siem_log_filter           = string
  })
  default = {
    alert_notification_emails = []
    enable_siem_pubsub_sink   = false
    siem_log_filter           = "logName:\"cloudaudit.googleapis.com\" OR resource.type=\"gce_subnetwork\""
  }
}
