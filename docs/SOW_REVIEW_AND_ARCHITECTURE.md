# KRIDE SAP HANA on GCP — SOW Review, Revised Scope & Terraform Architecture

> **Revised Scope Summary:** Engagement scope is restricted to **GCP Infrastructure Provisioning Only** (landing zone, VPC/Interconnect networking, FortiGate-VM & Cloud Armor edge, empty SAP-certified VMs/disks, Backint GCS buckets, and Cloud Monitoring/Logging). **OS/SAP/HANA installation, data/VM migration, cutover, DR drill execution, and the 2-week hypercare support are removed and shifted to KRIDE / SAP Support Partner.**

---

## 1. SOW Revision Inputs (`KRIDE-SAP_HANA_GCP_Migration-SOW.docx`)

### A. Sections to Revise or Remove

| SOW Section | Current Content | Required Revision (Infra-Only Scope) |
| :--- | :--- | :--- |
| **Sec 2: Executive Summary** | Covers *"design, build and migration... cutover, a DR drill, hypercare and handover"* | Revise to *"design, Terraform Infrastructure-as-Code (IaC) provisioning, infrastructure readiness verification, and handover of the GCP DC & DR landing zone"*. |
| **Sec 4: Proposed Solution** | Includes *Migration tooling* row (temp IPSec VPN, HSR from ESDS, SWPM, M2VM) | Remove migration tooling row from deliverables; keep Partner Interconnect & FortiGate perimeter. |
| **Sec 6: Scope of Activity** | Includes Waves 1–3 migration, HANA/SAP installs, `saptune`, Backint config, backup/restore tests, cutover, DR drill, ESDS decommission checklist, 2 weeks hypercare | Retain **only** kick-off, infra discovery/LLD sign-off, Org/Project/IAM/Org-Policy setup, VPC/Subnets/Firewall/NAT/IAP, FortiGate-VM deployment (basic interface/LB plumbing; confirm rule migration vs empty), Partner Interconnect attachments, empty Compute/PD provisioning, GCS buckets, Cloud Armor & Cloud Monitoring alerts, As-Built & Terraform handover. |
| **Sec 6: Responsibility Matrix** | Assigns Crayon to migrate SAP systems, run cutover & DR drill | Shift SAP installation, HSR/SWPM/M2VM migration, cutover, DR drill, and hypercare to **KRIDE & SAP Support Partner**. Remove ESDS server/backup access pre-requisites unless needed for sizing discovery. |
| **Sec 7: Pre-requisites** | Requires ESDS root/SAP/HANA passwords, SAP S-user media access, migration windows | Remove OS/SAP/HANA credentials and ESDS migration access; retain GCP Org/Billing access, MPLS Partner Interconnect order, FortiGate license decision (PAYG vs BYOL) + rule export, quota approvals, and finalized sizing. |
| **Sec 9: Out of Scope** | Lists SAP functional changes, license purchases, 3rd-party tools, post-hypercare managed services | Explicitly **add** to Out of Scope: (1) OS tuning (`saptune`), SAP/HANA installation & Basis configuration, (2) Data/VM/DB migration & temporary migration VPN, (3) Production cutover & DR drill execution, (4) Hypercare & post-handover operational support. |
| **Sec 10: Timeline** | Ends incomplete: `"Total Activity Time for this implementation is: "` | Populate realistic infra-only timeline (typically **3–4 weeks** post pre-requisites & MPLS lead time). |

---

## 2. Critical Technical, BOM & Sizing Gaps Found

Reviewing `Extension_of_cloud_hosting_service_final.pdf` (ESDS Annexure-1) alongside `Axalin_SAPHANA-PayG.xlsx`, `Axalin_SAPHANA-1YrCUD.xlsx`, and `Axalin_SAPHANA-3YrCUD.xlsx` revealed the following discrepancies and pending SKUs that **must be confirmed before onboarding**:

1. **Missing Inter-Region Replication Egress Cost (`B49 = 0`)**
   - Row `A48` notes `DC->DR HANA replication 2,294 GiB (25 Mbps @30%)`, but row `B49` (`Network Inter Region Data Transfer Out from Mumbai to Delhi`) has **quantity `0` and `$0.00`**.
   - **Action:** Update the pricing estimate to include `2,294 GiB` inter-region egress from `asia-south1` to `asia-south2` before commercial sign-off.
2. **FortiGate-VM Marketplace SKU & Licensing Pending (`A22`, `A37`)**
   - Calculator explicitly states *"licence via Marketplace, not in calculator"*.
   - **Action:** Confirm **BYOL vs Marketplace PAYG**, FortiGate license tier (UTP/Enterprise), and exact Marketplace image SKU. Also note that GCP multi-NIC FortiGate HA requires **4 separate VPCs** (`untrust`, `workload`, `hasync`, `mgmt`) and External/Internal Passthrough NLBs.
3. **Cloud Armor Enterprise & Load Balancer SKU Gap (`B65–B67`)**
   - BOM includes Cloud Armor Enterprise Paygo Enrollment (`$200`) + Data Processing (`4,589 GiB = $344.18`), **but includes no Google Cloud Load Balancer SKU**.
   - **Action:** Confirm Cloud Armor Enterprise enrollment on the billing account and whether protection attaches to Regional External Passthrough NLBs in front of FortiGate-VM.
4. **Boot Disks Too Small & HANA Disk Throughput Risk (`A9–A44`)**
   - BOM allocates only **`10 GB` boot disks** for SLES for SAP VMs (`A9, A13, A17, A21, A28, A32, A36`). SLES for SAP images on GCP require **`>= 30–50 GB`** for OS + `/var` + swap.
   - BOM allocates **`832 GB` `pd-ssd` total** for HANA `/hana/data` + `/hana/log` (`A41`, `A44`). In GCP, `pd-ssd` throughput scales at `0.48 MB/s per GB`: splitting `832 GB` into e.g. `512 GB` data (`~245 MB/s`) + `320 GB` log (`~153 MB/s`) falls **below SAP HANA KPIs** (`400 MB/s` read data, `250 MB/s` write log).
   - **Action:** Validate actual HANA DB size & HCMT results in discovery; increase `pd-ssd` capacity or switch `/hana/data` & `/hana/log` to **`hyperdisk-balanced`** (supported on N2).
5. **Windows Server Version Mismatch (`A5` vs `B4`)**
   - ESDS Annexure-1 lists **Windows Server 2016 Standard**, while the GCP BOM prices **Windows Server 2022 Datacenter Edition**. Confirm with KRIDE's add-on application vendor that Windows Server 2022 is supported.
6. **RAM Sizing Adjustments & DR Pilot-Light vs CUDs**
   - ESDS QA (`A.3`), Prod #2 (`A.4 #2`), and Prod #3 (`A.4 #3`) had **24 GB RAM**; GCP BOM maps them to `n2-standard-8` / `n2-highmem-4` (**32 GB RAM**).
   - In `1YrCUD` and `3YrCUD` sheets, DR VMs and SLES licenses are committed **24×7 (730 hrs/mo)**. If KRIDE adopts **DR pilot-light** (keeping DR app servers stopped), exclude DR app servers from 24×7 CUDs.
7. **Optional DC HANA HA Node**
   - SOW Section 4 mentions an optional 2nd HANA node at DC for automatic failover, which is **not** in the BOM. Parameterized in Terraform via `enable_dc_hana_ha_node`.
8. **Customer/File Naming Clean-up & 3rd-Party Tools**
   - Pricing sheets are named `Axalin_SAPHANA-*.xlsx` (internal template name) — rename to `KRIDE` in final commercial BOM.
   - Antivirus/HIPS (`4+3+4`), SIEM (`9+5`), VAPT, and DRM tool (`4` in DR — replaced by native HSR + Terraform) remain outside GCP BOM; Terraform provides an optional Pub/Sub log sink (`enable_siem_pubsub_sink`) for SIEM integration.

---

## 3. Target Infrastructure Topology in Terraform

```mermaid
flowchart TB
  subgraph Org["KRIDE GCP Organization (India-Only Org Policy: asia-south1 & asia-south2)"]
    subgraph ProdProj["Prod & DR Project (Shared VPC Host)"]
      subgraph DC["Primary DC: asia-south1 (Mumbai)"]
        DC_EIP["2x Static Public IPs"] --> DC_NLB_EXT["External Passthrough NLB + Cloud Armor"]
        DC_NLB_EXT --> FGT_DC["FortiGate-VM HA Pair (n2-standard-4 x2, 4 NICs)"]
        FGT_DC --> DC_NLB_INT["Internal Passthrough NLB"]
        DC_CR["Cloud Router + 50 Mbps Partner Interconnect (MPLS)"]
        subgraph DC_Subnets["Workload VPC (Shared)"]
          DC_APP["snet-dc-sap-prod-app: Prod #1/#2 (n2-standard-8), Prod #3 ASCS (n2-highmem-4)"]
          DC_HANA["snet-dc-sap-prod-hana: Prod HANA (n2-highmem-32, pd-ssd/hyperdisk)"]
        end
        DC_BKT["GCS Backint Bucket (5 TiB Standard, Mumbai)"]
      end

      subgraph DR["Disaster Recovery: asia-south2 (Delhi)"]
        DR_EIP["2x Static Public IPs"] --> FGT_DR["FortiGate-VM Single (n2-standard-4)"]
        DR_CR["Cloud Router + 50 Mbps Partner Interconnect (MPLS)"]
        subgraph DR_Subnets["Workload VPC (DR)"]
          DR_APP["snet-dr-sap-prod-app: DR #1/#2 (n2-standard-8), DR #3 (n2-highmem-4)"]
          DR_HANA["snet-dr-sap-prod-hana: DR HANA (n2-highmem-32, pd-ssd/hyperdisk)"]
        end
        DR_BKT["GCS Backint Bucket (1 TiB Standard, Delhi)"]
      end

      DC_HANA -. "Async HANA System Replication (Customer/Basis Scope)" .-> DR_HANA
    end

    subgraph NonProdProj["Non-Prod Project (Shared VPC Service Project)"]
      NP_SUB["snet-dc-sap-nonprod: Win Add-on (n2-highmem-4), Dev HANA (n2-highmem-32), QA App (n2-standard-8)"]
    end

    DC_Subnets --> NP_SUB
  end
```
