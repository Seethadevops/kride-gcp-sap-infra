# KRIDE SAP HANA on GCP — Infrastructure-as-Code (Terraform)

Production-ready Terraform repository for provisioning KRIDE's GCP landing zone, segmented networking, Partner Interconnect, FortiGate-VM security perimeter, SAP-certified Compute Engine VMs, storage layouts, Backint Cloud Storage buckets, and Cloud Monitoring/Logging.

> **Revised Scope Notice:** This codebase implements **GCP Infrastructure Provisioning Only** (landing zone, network, edge firewall, empty compute/storage, backup buckets, monitoring). OS/SAP/HANA software installation, data migration, cutover, DR drill execution, and post-go-live hypercare are **out of scope**.

### Documentation Included
- [`docs/SOW_REVIEW_AND_ARCHITECTURE.md`](docs/SOW_REVIEW_AND_ARCHITECTURE.md) — SOW review, BOM discrepancies, and target Mermaid architecture diagram
- [`docs/REVISED_SOW_INPUTS.md`](docs/REVISED_SOW_INPUTS.md) — Copy-paste-ready revised SOW wording (Infra-Only Scope)
- [`docs/PENDING_SKUS_AND_SIZING_CHECKLIST.md`](docs/PENDING_SKUS_AND_SIZING_CHECKLIST.md) — Onboarding checklist for all `PENDING_*` SKUs, sizing, and customer inputs

---

## Architecture Overview

- **Regions (India Data Residency):**
  - **Primary DC:** `asia-south1` (Mumbai) — Prod, Non-Prod (Dev/QA/Add-on), HA FortiGate-VM pair across `asia-south1-a` & `asia-south1-b`
  - **Disaster Recovery:** `asia-south2` (Delhi) — DR Prod replica (`dr-01`..`dr-04`) + single FortiGate-VM (`dr-05`)
- **Projects (Shared VPC Model):**
  - `prod_project_id`: Hosts Shared VPCs (`vpc-kride-untrust`, `vpc-kride-sap-workload`, `vpc-kride-hasync`, `vpc-kride-mgmt`), FortiGate perimeter, Partner Interconnect, Prod DC VMs, DR VMs, and Backint GCS buckets.
  - `nonprod_project_id`: Shared VPC Service Project hosting Dev HANA, QA App, and Windows Add-on VMs.
- **Module Structure (Built on Official Google Verified Modules — `terraform-google-modules/*`):**
  - `modules/governance` — Uses `terraform-google-modules/project-factory/google` (`~> 18.0`), `org-policy/google` (`~> 7.0`), `service-accounts/google` (`~> 4.5`), and `iam/google//modules/projects_iam` (`~> 8.0`) for projects/APIs, India-only Org Policies, least-privilege Service Accounts, IAM groups, and Billing Budgets.
  - `modules/network` — Uses `terraform-google-modules/network/google` (`~> 10.0`) and `cloud-router/google` (`~> 7.0`) for the 4 segmented VPCs (required for multi-NIC FortiGate), Shared VPC attachment, subnets with Flow Logs & Private Google Access, firewall rules, 4 Static External IPs, Partner Interconnect 50 Mbps VLAN attachments, and optional Cloud NAT.
  - `modules/security_edge` — FortiGate-VM HA pair (DC) with External & Internal Passthrough NLBs, DR FortiGate-VM, Cloud Armor Network Edge DDoS policies.
  - `modules/sap_landscape` — Uses `terraform-google-modules/vm/google//modules/instance_template` & `compute_instance` (`~> 13.0`) for SAP-certified N2 VMs (`n2-highmem-32`, `n2-standard-8`, `n2-highmem-4`), dedicated HANA disks (`/hana/data`, `/hana/log`, `/hana/shared`, `/usr/sap`), daily snapshot schedules, optional DC HANA HA node, and optional DR pilot-light schedule.
  - `modules/backup_observability` — Uses `terraform-google-modules/cloud-storage/google//modules/simple_bucket` (`~> 12.0`) for GCS Backint buckets in Mumbai & Delhi, plus Cloud Monitoring alerts and optional Pub/Sub log sink for external SIEM integration.

---

## Pending Inputs Required Before Onboarding (`PENDING_*`)

1. **GCP Onboarding:** Numeric `organization_id`, `billing_account_id`, project IDs (`prod_project_id`, `nonprod_project_id`), Terraform GCS state bucket, IAM group emails.
2. **FortiGate-VM Marketplace SKU:** Confirm `PAYG` vs `BYOL` licensing and exact Marketplace image family (`fortinet-fgtondemand-*` vs `fortinet-fgt-*`), plus existing vUTM rule/VPN export.
3. **Cloud Armor Enterprise & LB:** Confirm Cloud Armor Enterprise enrollment on the billing/project and External Passthrough NLB vs Application LB architecture.
4. **SAP Storage & HCMT Sizing:** Confirm actual HANA DB size and whether `pd-ssd` (832 GB baseline) meets SAP HCMT throughput KPIs (250 MB/s write on `/hana/log`, 400 MB/s read on `/hana/data`) or should switch to `hyperdisk-balanced` / larger `pd-ssd`.
5. **OS Versions:** Confirm Windows Server 2022 Datacenter (BOM) vs Windows Server 2016 Std (ESDS) and SLES for SAP 15 SP version.
6. **Network & Interconnect:** Confirm non-overlapping VPC CIDRs and KRIDE on-prem MPLS LAN CIDRs (`customer_onprem_cidrs`), and order MPLS Partner Interconnect circuits in Mumbai & Delhi.

---

## Deployment Sequence

```bash
# 1. Copy and populate variables
cp terraform.tfvars.example terraform.tfvars

# 2. Configure remote GCS state backend in versions.tf, then initialize
terraform init

# 3. Review execution plan
terraform plan -out=tfplan

# 4. Apply infrastructure
terraform apply tfplan
```

After `terraform apply`:
1. Retrieve `partner_interconnect_pairing_keys` from `terraform output` and provide them to KRIDE's MPLS carrier.
2. Once the carrier provisions the VLAN attachments, set `partner_interconnect_config.admin_enabled = true` and re-apply.
3. Hand over `sap_vm_inventory`, `backint_backup_buckets`, and `fortigate_endpoints` to KRIDE / SAP Basis partner for OS tuning (`saptune`), HANA/SAP installation, and migration.
