# Dynatrace Synthetic ActiveGate Layer

This module deploys the Synthetic ActiveGate layer for Dynatrace monitoring infrastructure. It creates Windows VMs with load balancing, networking, and high availability components.

## Architecture Overview

The Synthetic ActiveGate layer includes:
- **Windows VMs**: Configurable number of Windows Server 2022 VMs
- **Internal Load Balancer**: Distributes traffic across Synthetic ActiveGate VMs
- **Network Security Group**: Controls traffic with RDP, HTTP/HTTPS, and Dynatrace-specific rules
- **User Defined Routes**: Custom routing for traffic management
- **Availability Set**: Ensures high availability across fault domains
- **Public IP**: For external access to the load balancer

## Dependencies

This layer depends on the Foundation layer which provides:
- Virtual Network
- Subnets (Synthetic ActiveGate subnet)
- Resource Groups

## Usage

```hcl
module "synthetic_activegate" {
  source = "./dynatrace/synthetic-activegate"
  
  inputs = {
    foundation = {
      virtual_network = {
        name                = "vnet-dynatrace-prod-eus-01"
        resource_group_name = "rg-dynatrace-prod-eus-01"
      }
      syntheticactivegate_subnet = {
        name = "snet-dynatrace-syntheticactivegate-prod-eus-01"
      }
    }
    
    syntheticactivegate = {
      vm_count              = 2
      vm_size              = "Standard_D2s_v3"
      vm_admin_username    = "dynatraceadmin"
      vm_admin_password    = "YourSecurePassword123!"
      dynatrace_environment_id = "your-environment-id"
      dynatrace_api_token     = "your-api-token"
      environment          = "production"
      location            = "East US"
      
      security_rules = {
        "AllowRDP" = {
          priority                     = 1002
          direction                    = "Inbound"
          access                       = "Allow"
          protocol                     = "Tcp"
          source_port_range            = "*"
          destination_port_range       = "3389"
          source_address_prefix        = "10.0.0.0/16"
          destination_address_prefix   = "*"
        }
      }
      
      udr_routes = {
        "DefaultRoute" = {
          address_prefix         = "0.0.0.0/0"
          next_hop_type          = "Internet"
          next_hop_in_ip_address = null
        }
      }
      
      tags = {
        Environment = "production"
        Purpose     = "syntheticactivegate"
        Component   = "syntheticactivegate"
      }
    }
  }
}
```

## Configuration

### Variables

- **vm_count**: Number of Synthetic ActiveGate VMs to deploy (default: 2)
- **vm_size**: Azure VM size (default: "Standard_D2s_v3")
- **vm_admin_username**: Administrator username for VMs
- **vm_admin_password**: Administrator password for VMs (should be secure)
- **dynatrace_environment_id**: Dynatrace environment identifier
- **dynatrace_api_token**: Dynatrace API token for agent communication
- **environment**: Environment name (e.g., "production", "staging")
- **location**: Azure region for resource deployment

### Security Rules

The module includes default security rules for:
- HTTPS (port 443) - Inbound from any source
- HTTP (port 80) - Inbound from any source  
- RDP (port 3389) - Inbound from VNet only
- Dynatrace Agent (port 9999) - Inbound from any source

### Outputs

- **syntheticactivegate_vms**: Information about created VMs
- **syntheticactivegate_load_balancer**: Load balancer details and private IP
- **syntheticactivegate_public_ip**: Public IP information
- **syntheticactivegate_network_interfaces**: Network interface details
- **syntheticactivegate_availability_set**: Availability set information
- **syntheticactivegate_summary**: Deployment summary

## Deployment Order

1. Deploy Foundation layer first
2. Deploy Synthetic ActiveGate layer (this module)
3. Optionally deploy ActiveGate layer

## Features

- ✅ **High Availability**: Availability set with fault domain distribution
- ✅ **Load Balancing**: Internal load balancer for traffic distribution
- ✅ **Security**: Network Security Group with appropriate rules
- ✅ **Scalability**: Configurable VM count
- ✅ **Monitoring**: Dynatrace agent auto-installation
- ✅ **Networking**: UDR for custom routing
- ✅ **Windows Platform**: Windows Server 2022 Datacenter

## Notes

- VMs are configured with Premium SSD storage for optimal performance
- Dynatrace agent installation is automated via custom data script
- Private IP addresses are dynamically assigned within the subnet
- Load balancer uses static private IP for consistent access
