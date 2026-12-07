###############################################################################
# Google Verified Module: VPC Networks, Subnets & Firewall Rules
###############################################################################

module "vpc_untrust" {
  source  = "terraform-google-modules/network/google"
  version = "~> 10.0"

  project_id   = var.prod_project_id
  network_name = "vpc-kride-untrust"
  routing_mode = "GLOBAL"

  subnets = [
    {
      subnet_name               = "snet-dc-untrust"
      subnet_ip                 = var.network_cidrs.dc_untrust_cidr
      subnet_region             = var.dc_region
      subnet_private_access     = "true"
      subnet_flow_logs          = "true"
      subnet_flow_logs_interval = "INTERVAL_5_SEC"
      subnet_flow_logs_sampling = 0.5
      subnet_flow_logs_metadata = "INCLUDE_ALL_METADATA"
    },
    {
      subnet_name               = "snet-dr-untrust"
      subnet_ip                 = var.network_cidrs.dr_untrust_cidr
      subnet_region             = var.dr_region
      subnet_private_access     = "true"
      subnet_flow_logs          = "true"
      subnet_flow_logs_interval = "INTERVAL_5_SEC"
      subnet_flow_logs_sampling = 0.5
      subnet_flow_logs_metadata = "INCLUDE_ALL_METADATA"
    }
  ]
}

module "vpc_workload" {
  source  = "terraform-google-modules/network/google"
  version = "~> 10.0"

  project_id      = var.prod_project_id
  network_name    = "vpc-kride-sap-workload"
  routing_mode    = "GLOBAL"
  shared_vpc_host = true

  subnets = [
    {
      subnet_name               = "snet-dc-sap-prod-app"
      subnet_ip                 = var.network_cidrs.dc_sap_prod_app_cidr
      subnet_region             = var.dc_region
      subnet_private_access     = "true"
      subnet_flow_logs          = "true"
      subnet_flow_logs_interval = "INTERVAL_5_SEC"
      subnet_flow_logs_sampling = 0.5
      subnet_flow_logs_metadata = "INCLUDE_ALL_METADATA"
    },
    {
      subnet_name               = "snet-dc-sap-prod-hana"
      subnet_ip                 = var.network_cidrs.dc_sap_prod_hana_cidr
      subnet_region             = var.dc_region
      subnet_private_access     = "true"
      subnet_flow_logs          = "true"
      subnet_flow_logs_interval = "INTERVAL_5_SEC"
      subnet_flow_logs_sampling = 0.5
      subnet_flow_logs_metadata = "INCLUDE_ALL_METADATA"
    },
    {
      subnet_name               = "snet-dc-sap-nonprod"
      subnet_ip                 = var.network_cidrs.dc_sap_nonprod_cidr
      subnet_region             = var.dc_region
      subnet_private_access     = "true"
      subnet_flow_logs          = "true"
      subnet_flow_logs_interval = "INTERVAL_5_SEC"
      subnet_flow_logs_sampling = 0.5
      subnet_flow_logs_metadata = "INCLUDE_ALL_METADATA"
    },
    {
      subnet_name               = "snet-dr-sap-prod-app"
      subnet_ip                 = var.network_cidrs.dr_sap_prod_app_cidr
      subnet_region             = var.dr_region
      subnet_private_access     = "true"
      subnet_flow_logs          = "true"
      subnet_flow_logs_interval = "INTERVAL_5_SEC"
      subnet_flow_logs_sampling = 0.5
      subnet_flow_logs_metadata = "INCLUDE_ALL_METADATA"
    },
    {
      subnet_name               = "snet-dr-sap-prod-hana"
      subnet_ip                 = var.network_cidrs.dr_sap_prod_hana_cidr
      subnet_region             = var.dr_region
      subnet_private_access     = "true"
      subnet_flow_logs          = "true"
      subnet_flow_logs_interval = "INTERVAL_5_SEC"
      subnet_flow_logs_sampling = 0.5
      subnet_flow_logs_metadata = "INCLUDE_ALL_METADATA"
    }
  ]

  ingress_rules = [
    {
      name        = "fw-kride-workload-allow-iap"
      description = "Allow IAP SSH/RDP access to SAP VMs"
      priority    = 1000
      ranges      = ["35.235.240.0/20"]
      target_tags = ["sap-vm"]
      allow = [{
        protocol = "tcp"
        ports    = ["22", "3389"]
      }]
    },
    {
      name        = "fw-kride-workload-allow-sap-internal"
      description = "Allow SAP Prod/DR application and HANA internal traffic + HSR"
      priority    = 1100
      ranges = [
        var.network_cidrs.dc_sap_prod_app_cidr,
        var.network_cidrs.dc_sap_prod_hana_cidr,
        var.network_cidrs.dr_sap_prod_app_cidr,
        var.network_cidrs.dr_sap_prod_hana_cidr
      ]
      target_tags = ["sap-prod", "sap-dr"]
      allow = [{
        protocol = "tcp"
        ports = [
          "3200-3299",
          "3300-3399",
          "3600-3699",
          "30000-39999",
          "40000-49999",
          "50000-59999",
          "443",
          "8000-8443"
        ]
      }]
    },
    {
      name        = "fw-kride-workload-allow-nonprod-internal"
      description = "Allow Non-Prod Dev/QA/Add-on internal SAP traffic"
      priority    = 1150
      ranges      = [var.network_cidrs.dc_sap_nonprod_cidr]
      target_tags = ["sap-nonprod"]
      allow = [{
        protocol = "tcp"
        ports = [
          "3200-3299",
          "3300-3399",
          "3600-3699",
          "30000-39999",
          "50000-59999",
          "443",
          "445",
          "8000-8443"
        ]
      }]
    },
    {
      name        = "fw-kride-workload-allow-onprem-sap"
      description = "Allow KRIDE MPLS users to SAP App and Add-on servers"
      priority    = 1200
      ranges      = var.partner_interconnect_config.customer_onprem_cidrs
      target_tags = ["sap-app", "sap-addon"]
      allow = [{
        protocol = "tcp"
        ports    = ["3200-3299", "3300-3399", "3600-3699", "443", "8000-8443"]
      }]
    },
    {
      name        = "fw-kride-workload-allow-lb-healthchecks"
      description = "Allow GCP Load Balancer health check probes"
      priority    = 1300
      ranges      = ["35.191.0.0/16", "130.211.0.0/22"]
      target_tags = ["fortigate-vm", "sap-hana"]
      allow = [{
        protocol = "tcp"
      }]
    }
  ]
}

module "vpc_hasync" {
  source  = "terraform-google-modules/network/google"
  version = "~> 10.0"

  project_id   = var.prod_project_id
  network_name = "vpc-kride-hasync"
  routing_mode = "REGIONAL"

  subnets = [
    {
      subnet_name           = "snet-dc-hasync"
      subnet_ip             = var.network_cidrs.dc_hasync_cidr
      subnet_region         = var.dc_region
      subnet_private_access = "true"
    }
  ]

  ingress_rules = [
    {
      name        = "fw-kride-hasync-allow-all"
      description = "Allow FortiGate HA sync and heartbeat traffic"
      priority    = 1000
      ranges      = [var.network_cidrs.dc_hasync_cidr]
      allow = [{
        protocol = "all"
      }]
    }
  ]
}

module "vpc_mgmt" {
  source  = "terraform-google-modules/network/google"
  version = "~> 10.0"

  project_id   = var.prod_project_id
  network_name = "vpc-kride-mgmt"
  routing_mode = "GLOBAL"

  subnets = [
    {
      subnet_name           = "snet-dc-mgmt"
      subnet_ip             = var.network_cidrs.dc_mgmt_cidr
      subnet_region         = var.dc_region
      subnet_private_access = "true"
    },
    {
      subnet_name           = "snet-dr-mgmt"
      subnet_ip             = var.network_cidrs.dr_mgmt_cidr
      subnet_region         = var.dr_region
      subnet_private_access = "true"
    }
  ]
}

###############################################################################
# Shared VPC Service Project Attachment & Subnet IAM
###############################################################################

resource "google_compute_shared_vpc_service_project" "nonprod" {
  host_project    = var.prod_project_id
  service_project = var.nonprod_project_id

  depends_on = [module.vpc_workload]
}

data "google_project" "nonprod" {
  project_id = var.nonprod_project_id
}

resource "google_compute_subnetwork_iam_member" "nonprod_subnet_user" {
  for_each = toset([
    "serviceAccount:${data.google_project.nonprod.number}@cloudservices.gserviceaccount.com",
    "serviceAccount:service-${data.google_project.nonprod.number}@compute-system.iam.gserviceaccount.com"
  ])

  project    = var.prod_project_id
  region     = var.dc_region
  subnetwork = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-nonprod"].name
  role       = "roles/compute.networkUser"
  member     = each.value
}

###############################################################################
# Static External IPv4 Addresses (2 DC + 2 DR per BOM)
###############################################################################

resource "google_compute_address" "dc_ext_ip_1" {
  project      = var.prod_project_id
  name         = "eip-kride-dc-fgt-vip"
  region       = var.dc_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

resource "google_compute_address" "dc_ext_ip_2" {
  project      = var.prod_project_id
  name         = "eip-kride-dc-fgt-mgmt"
  region       = var.dc_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

resource "google_compute_address" "dr_ext_ip_1" {
  project      = var.prod_project_id
  name         = "eip-kride-dr-fgt-vip"
  region       = var.dr_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

resource "google_compute_address" "dr_ext_ip_2" {
  project      = var.prod_project_id
  name         = "eip-kride-dr-fgt-mgmt"
  region       = var.dr_region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  labels       = var.labels
}

###############################################################################
# Google Verified Module: Cloud Router (+ Optional Cloud NAT) & Interconnect
###############################################################################

module "dc_router" {
  source  = "terraform-google-modules/cloud-router/google"
  version = "~> 7.0"

  name    = "cr-kride-dc-mumbai"
  project = var.prod_project_id
  region  = var.dc_region
  network = module.vpc_workload.network_name

  bgp = {
    asn = var.partner_interconnect_config.dc_router_asn
  }

  nats = var.enable_cloud_nat ? [
    {
      name                               = "nat-kride-dc-sap"
      source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
      subnetworks = [
        {
          name                    = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-prod-app"].id
          source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
        },
        {
          name                    = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-prod-hana"].id
          source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
        },
        {
          name                    = module.vpc_workload.subnets["${var.dc_region}/snet-dc-sap-nonprod"].id
          source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
        }
      ]
    }
  ] : []
}

module "dr_router" {
  source  = "terraform-google-modules/cloud-router/google"
  version = "~> 7.0"

  name    = "cr-kride-dr-delhi"
  project = var.prod_project_id
  region  = var.dr_region
  network = module.vpc_workload.network_name

  bgp = {
    asn = var.partner_interconnect_config.dr_router_asn
  }

  nats = var.enable_cloud_nat ? [
    {
      name                               = "nat-kride-dr-sap"
      source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
      subnetworks = [
        {
          name                    = module.vpc_workload.subnets["${var.dr_region}/snet-dr-sap-prod-app"].id
          source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
        },
        {
          name                    = module.vpc_workload.subnets["${var.dr_region}/snet-dr-sap-prod-hana"].id
          source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
        }
      ]
    }
  ] : []
}

resource "google_compute_interconnect_attachment" "dc_partner" {
  count = var.partner_interconnect_config.enable_attachments ? 1 : 0

  project                  = var.prod_project_id
  name                     = "vlan-kride-dc-mpls-50m"
  region                   = var.dc_region
  router                   = module.dc_router.router.id
  type                     = "PARTNER"
  edge_availability_domain = var.partner_interconnect_config.dc_edge_availability_domain
  bandwidth                = var.partner_interconnect_config.dc_vlan_bandwidth
  admin_enabled            = var.partner_interconnect_config.admin_enabled
}

resource "google_compute_interconnect_attachment" "dr_partner" {
  count = var.partner_interconnect_config.enable_attachments ? 1 : 0

  project                  = var.prod_project_id
  name                     = "vlan-kride-dr-mpls-50m"
  region                   = var.dr_region
  router                   = module.dr_router.router.id
  type                     = "PARTNER"
  edge_availability_domain = var.partner_interconnect_config.dr_edge_availability_domain
  bandwidth                = var.partner_interconnect_config.dr_vlan_bandwidth
  admin_enabled            = var.partner_interconnect_config.admin_enabled
}
