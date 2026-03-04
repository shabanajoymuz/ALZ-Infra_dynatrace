# Foundation Layer Outputs

# Resource Group Outputs
output "resource_groups" {
  description = "Resource group information"
  value = {
    for k, v in module.resource_group : k => {
      name     = v.name
      location = v.location
      id       = v.id
    }
  }
}

# Virtual Network Outputs
output "virtual_network" {
  description = "Virtual network information"
  value = {
    name                = module.virtual_network.name
    id                  = module.virtual_network.id
    resource_group_name = module.virtual_network.resource_group_name
    address_space       = module.virtual_network.address_space
  }
}

# Subnet Outputs
output "activegate_subnet" {
  description = "ActiveGate subnet information"
  value = {
    name           = module.activegate_subnet.name
    id             = module.activegate_subnet.id
    address_prefix = module.activegate_subnet.address_prefixes[0]
  }
}

output "syntheticactivegate_subnet" {
  description = "Synthetic ActiveGate subnet information"
  value = {
    name           = module.syntheticactivegate_subnet.name
    id             = module.syntheticactivegate_subnet.id
    address_prefix = module.syntheticactivegate_subnet.address_prefixes[0]
  }
}

output "private_endpoint_subnet" {
  description = "Private Endpoint subnet information"
  value = {
    name           = module.private_endpoint_subnet.name
    id             = module.private_endpoint_subnet.id
    address_prefix = module.private_endpoint_subnet.address_prefixes[0]
  }
}

# Summary Output for Easy Reference
output "network_summary" {
  description = "Network configuration summary"
  value = {
    virtual_network = {
      name          = module.virtual_network.name
      address_space = module.virtual_network.address_space
    }
    subnets = {
      activegate = {
        name           = module.activegate_subnet.name
        address_prefix = module.activegate_subnet.address_prefixes[0]
      }
      syntheticactivegate = {
        name           = module.syntheticactivegate_subnet.name
        address_prefix = module.syntheticactivegate_subnet.address_prefixes[0]
      }
      private_endpoints = {
        name           = module.private_endpoint_subnet.name
        address_prefix = module.private_endpoint_subnet.address_prefixes[0]
      }
    }
  }
}

