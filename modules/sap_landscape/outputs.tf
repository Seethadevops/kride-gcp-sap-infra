output "vm_inventory" {
  value = {
    app_vms = {
      for k, v in google_compute_instance.app_vm : k => {
        name         = v.name
        zone         = v.zone
        machine_type = v.machine_type
        internal_ip  = v.network_interface[0].network_ip
        self_link    = v.self_link
      }
    }
    hana_vms = {
      for k, v in google_compute_instance.hana_vm : k => {
        name         = v.name
        zone         = v.zone
        machine_type = v.machine_type
        internal_ip  = v.network_interface[0].network_ip
        self_link    = v.self_link
      }
    }
  }
}
