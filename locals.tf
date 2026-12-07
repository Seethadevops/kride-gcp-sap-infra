locals {
  base_labels = merge(var.common_labels, {
    compliance = "india-data-residency"
  })

  prod_labels = merge(local.base_labels, {
    environment = "prod"
  })

  dr_labels = merge(local.base_labels, {
    environment = "dr"
  })

  nonprod_labels = merge(local.base_labels, {
    environment = "nonprod"
  })
}
