# Synthetic ActiveGate Layer Outputs

# Revised outputs.tf without locals

# syntheticactivegate Network Security Group
output "syntheticactivegate_nsg" {
  description = "syntheticactivegate Network Security Group information"
  value = [
    for nsg in module.syntheticactivegate_nsg : {
      name = try(nsg.nsg_name, null)
      id   = try(nsg.nsg_id, null)
    }
  ]
}

// # syntheticactivegate Load Balancer
// output "syntheticactivegate_load_balancer" {
//   description = "syntheticactivegate Load Balancer information"
//   value = [
//     for lb in module.syntheticactivegate_load_balancer : {
//       name       = try(lb.lb_name, null)
//       id         = try(lb.lb_id, null)
//       private_ip = try(lb.lb_frontend_ip_configurations["syntheticactivegate-frontend"].private_ip_address, null)
//     }
//   ]
// }

# syntheticactivegate Virtual Machines
output "syntheticactivegate_vms" {
  description = "syntheticactivegate Virtual Machines information"
  value = [
    for idx, vm in module.syntheticactivegate_vms : {
      name       = try(vm.vm_name, null)
      id         = try(vm.vm_id, null)
      private_ip = try(module.syntheticactivegate_network_interfaces[idx].nic_private_ip_address, null)
    }
  ]
}

# syntheticactivegate Network Interfaces
output "syntheticactivegate_network_interfaces" {
  description = "syntheticactivegate Network Interfaces information"
  value = [
    for nic in module.syntheticactivegate_network_interfaces : {
      name       = try(nic.nic_name, null)
      id         = try(nic.nic_id, null)
      private_ip = try(nic.nic_private_ip_address, null)
    }
  ]
}



// # Summary
// output "syntheticactivegate_summary" {
//   description = "Synthetic ActiveGate deployment summary"
//   value = {
//     vm_count          = var.inputs.syntheticactivegate.vm_count
//     subnet_used       = data.azurerm_subnet.syntheticactivegate_subnet.name
//     load_balancer_ip  = module.syntheticactivegate_load_balancer.lb_frontend_ip_configurations["syntheticactivegate-frontend"].private_ip_address
//     public_ip         = module.syntheticactivegate_public_ip.pip_ip_address
//     environment       = var.inputs.syntheticactivegate.environment
//     location          = var.inputs.syntheticactivegate.location
//   }
// }
