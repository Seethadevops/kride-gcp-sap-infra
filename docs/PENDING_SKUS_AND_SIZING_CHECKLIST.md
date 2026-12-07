# Pending SKUs, Sizing & Onboarding Inputs Checklist

Before running `terraform apply` on onboarding, resolve each item below and update `terraform.tfvars` (copied from `terraform.tfvars.example`) and `versions.tf`.

| # | Category | Terraform Variable / File | Current Placeholder / Default | Required Input & Action | Owner |
| :- | :--- | :--- | :--- | :--- | :--- |
| 1 | **TF State** | `versions.tf` (`backend "gcs"`) | `PENDING_TF_STATE_BUCKET` | Create/provide dedicated GCS bucket for Terraform remote state with versioning enabled. | Crayon / KRIDE |
| 2 | **GCP Org & Billing** | `organization_id`, `billing_account_id`, `prod_project_id`, `nonprod_project_id` | `PENDING_NUMERIC_ORG_ID`, `PENDING_BILLING_ACCOUNT_ID`, `PENDING_*_PROJECT_ID` | Confirm whether Terraform creates projects (`create_projects = true`) or uses existing projects (`false`). | KRIDE |
| 3 | **IAM & Labels** | `iam_groups.*`, `common_labels` | `PENDING_*_GROUP@kride.in`, `PENDING_COST_CENTER`, `PENDING_OWNER_TAG` | Provide Cloud Identity / Google Workspace group emails and billing cost center/owner tags. | KRIDE |
| 4 | **VPC & MPLS CIDRs** | `network_cidrs`, `customer_onprem_cidrs` | `10.100.0.0/16`, `10.101.0.0/16`, `192.168.0.0/16` | Verify non-overlapping RFC1918 CIDRs with KRIDE's MPLS/ESDS networks and confirm MPLS LAN subnets. | KRIDE / Network |
| 5 | **FortiGate SKU** | `fortigate_config.license_model`, `fortigate_config.image_family_or_name` | `PENDING_PAYG_OR_BYOL`, `PENDING_FORTIGATE_IMAGE_FAMILY` | Decide Marketplace **PAYG** vs **BYOL** (and bundle tier); provide exact GCP Marketplace image family and export of existing ESDS vUTM rules. | KRIDE / Crayon |
| 6 | **Cloud Armor & LB** | `cloud_armor_config` | `enable_policy = true`, `network_ddos_protection = true` | Confirm Cloud Armor Enterprise enrollment on billing account and add Regional External Passthrough NLB SKU to commercial BOM. | Crayon / KRIDE |
| 7 | **OS Images** | `os_images.sles_for_sap_image`, `os_images.windows_image` | `suse-sap-cloud/sles-15-sp5-sap`, `windows-cloud/windows-2022` | Confirm exact SLES 15 SP version (PAYG vs BYOS) and whether Windows Add-on supports **Windows Server 2022** (BOM) vs **2016** (ESDS). | KRIDE / SAP Partner |
| 8 | **HANA Storage & HCMT** | `sap_sizing.prod_hana_*`, `prod_hana_disk_type` | `512 GB` data + `320 GB` log (`pd-ssd`) | Confirm actual HANA DB size in discovery. Validate whether `832 GB pd-ssd` passes SAP HCMT KPIs or switch to `hyperdisk-balanced` / larger `pd-ssd`. Confirm `50 GB` boot disks (up from `10 GB` in BOM). | SAP Partner / Crayon |
| 9 | **Optional DC HANA HA** | `enable_dc_hana_ha_node` | `false` | Confirm if optional 2nd HANA node at DC (`asia-south1-b`) is opted in (requires BOM change control). | KRIDE |
| 10 | **DR Pilot Light & CUDs** | `dr_app_pilot_light`, `billing_budget_amounts` | `false`, `$11,000` / `$3,500` | Confirm warm standby vs pilot-light (`TERMINATED` DR app VMs) and update 1Yr/3Yr CUDs accordingly. Also add missing `2,294 GiB` Mumbai→Delhi replication egress (`B49`) to BOM. | KRIDE / Crayon |
| 11 | **Backint Buckets & Alerts** | `backup_config.dc_bucket_name`, `dr_bucket_name`, `alert_notification_emails` | `PENDING_*_BACKINT_BUCKET_NAME`, `[]` | Provide globally unique GCS bucket names, final retention days, alert emails, and whether `enable_siem_pubsub_sink` is needed for SIEM. | KRIDE |
