# Revised outputs.tf without locals

# ActiveGate Network Security Group
output "activegate_nsg" {
  description = "ActiveGate Network Security Group information"
  value = [
    for nsg in module.activegate_nsg : {
      name = try(nsg.nsg_name, null)
      id   = try(nsg.nsg_id, null)
    }
  ]
}

// # ActiveGate Load Balancer
// output "activegate_load_balancer" {
//   description = "ActiveGate Load Balancer information"
//   value = [
//     for lb in module.activegate_load_balancer : {
//       name       = try(lb.lb_name, null)
//       id         = try(lb.lb_id, null)
//       private_ip = try(lb.lb_frontend_ip_configurations["oneagent-frontend"].private_ip_address, null)
//     }
//   ]
// }

# ActiveGate Virtual Machines
output "activegate_vms" {
  description = "ActiveGate Virtual Machines information"
  value = [
    for idx, vm in module.activegate_vms : {
      name       = try(vm.vm_name, null)
      id         = try(vm.vm_id, null)
      private_ip = try(module.activegate_network_interfaces[idx].nic_private_ip_address, null)
    }
  ]
}

# ActiveGate Network Interfaces
output "activegate_network_interfaces" {
  description = "ActiveGate Network Interfaces information"
  value = [
    for nic in module.activegate_network_interfaces : {
      name       = try(nic.nic_name, null)
      id         = try(nic.nic_id, null)
      private_ip = try(nic.nic_private_ip_address, null)
    }
  ]
}

// # ActiveGate Availability Set
// output "activegate_availability_set" {
//   description = "ActiveGate Availability Set information"
//   value = [
//     for avs in module.activegate_availability_set : {
//       name = try(avs.availability_set_name, null)
//       id   = try(avs.availability_set_id, null)
//     }
//   ]
// }
