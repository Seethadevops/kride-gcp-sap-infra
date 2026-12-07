output "vm_inventory" {
  value = {
    app_vms = {
      for k, v in module.app_vm : k => {
        name         = v.instances_details[0].name
        zone         = v.instances_details[0].zone
        machine_type = v.instances_details[0].machine_type
        internal_ip  = v.instances_details[0].network_interface[0].network_ip
        self_link    = v.instances_self_links[0]
      }
    }
    hana_vms = {
      for k, v in module.hana_vm : k => {
        name         = v.instances_details[0].name
        zone         = v.instances_details[0].zone
        machine_type = v.instances_details[0].machine_type
        internal_ip  = v.instances_details[0].network_interface[0].network_ip
        self_link    = v.instances_self_links[0]
      }
    }
  }
}
