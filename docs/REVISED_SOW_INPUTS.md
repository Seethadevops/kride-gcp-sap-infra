# Revised SOW Text Inputs (GCP Infrastructure Setup Only)

Use the updated sections below to revise `KRIDE-SAP_HANA_GCP_Migration-SOW.docx` to match the updated **GCP Infrastructure Provisioning Only** scope (removing migration execution, cutover, DR drill execution, and hypercare support).

---

## 1. Revised Executive Summary (Replaces Sec 2)

> Rail Infrastructure Development Company (Karnataka) Limited (KRIDE) currently operates its SAP HANA landscape in the ESDS SAP HANA Community Cloud across a primary site (DC) and a disaster recovery (DR) site. KRIDE intends to migrate these workloads to Google Cloud Platform (GCP).
>
> Under this revised Statement of Work (SoW), **Crayon’s scope is limited strictly to the design and Terraform-automated provisioning of the target GCP cloud infrastructure** in `asia-south1` (Mumbai) for DC and `asia-south2` (Delhi) for DR, followed by infrastructure readiness verification and handover.
>
> **OS/SAP/HANA software installation, SAP Basis configuration, data/VM/database migration, production cutover, DR drill execution, ESDS decommissioning, and post-go-live hypercare support are excluded from Crayon’s scope** and will be executed by KRIDE and its designated SAP Support Partner.

---

## 2. Revised Scope of Activity (Replaces Sec 6)

1. **Kick-Off & Infrastructure Design (HLD / LLD):**
   - Confirm project stakeholders, GCP Organization/billing readiness, IP addressing plan, FortiGate licensing model (PAYG vs BYOL), and Partner Interconnect circuit details.
   - Produce and obtain sign-off on the GCP Infrastructure HLD and LLD (Projects, IAM, VPC/Subnets, Firewall/Edge, Hybrid Connectivity, Compute/Disk layout, Backup Buckets, and Monitoring).
2. **GCP Landing Zone & Governance (Terraform):**
   - Configure Production/DR and Non-Production GCP projects, billing linkage, IAM groups (`SAP Basis`, `Infra Admin`, `Read-Only`), least-privilege Service Accounts, India-only resource location Organization Policy (`asia-south1` and `asia-south2`), resource labels, and monthly billing budgets.
3. **Network, Edge Security & Hybrid Connectivity (Terraform):**
   - Provision segmented Custom VPCs (`untrust`, `workload` Shared VPC, `hasync`, `mgmt`), regional subnets with Private Google Access and VPC Flow Logs, least-privilege VPC firewall rules, 4 static external IPv4 addresses, and IAP / OS Login access.
   - Deploy FortiGate-VM HA pair (active/passive across two zones in `asia-south1`) with External & Internal Passthrough Load Balancers, and a single FortiGate-VM in `asia-south2` (basic network/interface provisioning; firewall policy import subject to KRIDE vUTM export).
   - Provision Cloud Routers and 50 Mbps Partner Interconnect VLAN attachments in Mumbai and Delhi and share pairing keys with KRIDE’s MPLS provider; activate attachments once provider circuits are ready.
   - Configure Cloud Armor Network Edge DDoS protection policies (subject to Cloud Armor Enterprise enrollment).
4. **SAP-Certified Compute, Storage & Backup Infrastructure (Terraform):**
   - Provision empty Compute Engine N2 VMs (`n2-highmem-32`, `n2-standard-8`, `n2-highmem-4`) with SLES for SAP and Windows Server base GCP images as per the finalized BOM.
   - Attach raw Persistent Disks (`pd-balanced` / `pd-ssd` or `hyperdisk-balanced` as finalized) sized for OS, `/hana/data`, `/hana/log`, `/hana/shared`, `/usr/sap`, and `/backup`, along with daily Persistent Disk snapshot schedules.
   - Create Cloud Storage buckets (`asia-south1` and `asia-south2`) with IAM permissions, versioning, and lifecycle retention policies for SAP HANA Backint backups.
5. **Observability & Handover:**
   - Configure baseline Cloud Monitoring alert policies (CPU, VM availability) and Cloud Audit Log retention (plus optional Pub/Sub log sink if SIEM integration is enabled).
   - Deliver the HLD, LLD, Terraform Infrastructure-as-Code repository, As-Built inventory, and conduct a single infrastructure handover walkthrough session.

---

## 3. Revised Responsibility Matrix (Replaces Sec 6 Table)

| Party | Primary Responsibilities | Key Outputs |
| :--- | :--- | :--- |
| **Crayon (GCP Infra Team)** | Design and provision GCP landing zone, VPCs, Partner Interconnect VLAN attachments, FortiGate-VM VMs/NLBs, Cloud Armor policies, empty SAP-certified VMs/disks, GCS Backint buckets, and Cloud Monitoring alerts via Terraform. | GCP Infrastructure deployed via Terraform, HLD/LLD, As-Built inventory, and Infra Handover. |
| **KRIDE (Customer)** | Provide GCP Org/Billing access, approve IP/sizing plan, procure Partner Interconnect MPLS circuits, decide FortiGate licensing (PAYG/BYOL) and provide vUTM rule export, procure 3rd-party AV/HIPS/SIEM/VAPT, and coordinate SAP Partner. | Pre-requisites, Design Sign-off, MPLS circuits, and Infra Acceptance Sign-off. |
| **SAP Support Partner / ESDS** | OS tuning (`saptune`), SAP HANA & SAP NetWeaver/S4 installation, Google Cloud Agent for SAP / Ops Agent / Backint setup, HCMT validation, data/DB/VM migration from ESDS, cutover, DR drill execution, hypercare, and ESDS decommissioning. | Migrated and validated SAP landscape on GCP. |

---

## 4. Revised Out of Scope (Add to Sec 9)

- **OS & SAP Basis Activities:** OS-level SAP tuning (`saptune`), filesystem creation/LVM striping, SAP HANA / SAP application installation, Backint agent configuration, HANA System Replication setup, and Pacemaker/SUSE HA clustering.
- **Migration Execution:** Temporary ESDS-to-GCP migration IPSec VPN setup, Migrate to Virtual Machines (M2VM), SAP SWPM system copy, HANA backup/restore or HSR migration, and mock migration runs.
- **Cutover, DR Drill & Hypercare:** Production cutover execution, DNS/interface switchover, DR failover/failback drill execution, ESDS decommissioning, and post-go-live hypercare (2 weeks removed) or 24x7 managed services.
- **Third-Party Licensing & Operations:** Purchase/configuration of FortiGate licenses (BYOL/Marketplace), Antivirus/HIPS, SIEM, VAPT, SAP licenses/S-user media, and telecom MPLS circuits.

---

## 5. Proposed Timeline (Completes Sec 10)

> **Total Activity Time for GCP Infrastructure Setup:** **3 to 4 Weeks** from formal Work Order receipt and completion of all Project Pre-requisites (excluding MPLS telecom provider lead time for Partner Interconnect circuit provisioning).
