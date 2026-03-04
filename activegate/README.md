# Dynatrace OneAgent Layer

This is the OneAgent deployment layer that depends on the foundation layer being deployed first.

## Deployment Order

```
1. Foundation Layer (Layer 1) ← Deploy this FIRST
2. OneAgent Layer (Layer 2)   ← Deploy this SECOND
3. Synthetic Layer (Layer 2)  ← Deploy this THIRD (parallel with OneAgent)
```

## Prerequisites

### Foundation Layer Must Be Deployed First
The OneAgent layer requires the following resources from the foundation layer:
-
- Virtual Network
- OneAgent Subnet 


### Required Variables
The following variables must be provided when deploying this layer:

```hcl
# Foundation layer outputs (required)

foundation_virtual_network = {
  name                = "vnet-dynatrace-prod-eus-01"
  id                  = "/subscriptions/.../virtualNetworks/vnet-dynatrace-prod-eus-01"
  resource_group_name = "rg-dynatrace-prod-eus-01"
  address_space       = ["10.0.0.0/16"]
}

foundation_oneagent_subnet = {
  name           = "snet-dynatrace-oneagent-prod-eus-01"
  id             = "/subscriptions/.../subnets/snet-dynatrace-oneagent-prod-eus-01"
  address_prefix = "10.0.1.0/24"
}

foundation_availability_set_id = "/subscriptions/.../availabilitySets/avset-dynatrace-prod-eus-01"

# OneAgent specific configuration (required)
vm_admin_password         = "YourSecurePassword123!"
dynatrace_environment_id  = "abc12345"
dynatrace_api_token      = "dt0c01.XXXXXXXXXXXXXXXX.XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
environment              = "production"
location                 = "East US"

# Optional variables
vm_size = "Standard_D2s_v3"  # Default: Standard_D2s_v3
```

## Usage Example

```hcl
# Step 1: Deploy Foundation Layer First
module "foundation" {
  source = "../foundation"
  
  environment = "production"
  location    = "East US"
  
  inputs = {
    resource_groups = {
      "rg1" = {
        name     = "rg-dynatrace-prod-eus-01"
        location = "East US"
        tags = {
          Environment = "production"
          Purpose     = "dynatrace-monitoring"
        }
      }
    }
    virtualnetwork = {
      resourcekey   = "rg1"
      address_space = ["10.0.0.0/16"]
      tags = {
        Environment = "production"
        Purpose     = "dynatrace-network"
      }
    }
    subnets = {
      oneagent = {
        address_prefix = "10.0.1.0/24"
      }
      synthetic = {
        address_prefix = "10.0.2.0/24"
      }
      private_endpoint = {
        address_prefix = "10.0.3.0/24"
      }
    }
  }
}

# Step 2: Deploy OneAgent Layer (depends on foundation)
module "oneagent" {
  source = "../oneagent"
  
  # Foundation dependencies
  foundation_resource_groups     = module.foundation.resource_groups
  foundation_virtual_network     = module.foundation.virtual_network
  foundation_oneagent_subnet     = module.foundation.oneagent_subnet
  foundation_availability_set_id = module.foundation.availability_set_id
  
  # OneAgent configuration
  vm_admin_password         = var.vm_admin_password
  dynatrace_environment_id  = var.dynatrace_environment_id
  dynatrace_api_token      = var.dynatrace_api_token
  environment              = var.environment
  location                 = var.location
  vm_size                  = var.vm_size
}
```

## What This Layer Deploys

### Virtual Machines
- **2 Ubuntu Linux VMs** for Dynatrace OneAgent
- VM Size: Standard_D2s_v3 (configurable)
- OS: Ubuntu 20.04 LTS
- Storage: Premium SSD (128GB)

### Networking
- **Network Security Group** with rules for:
  - HTTPS (443) - Inbound from anywhere
  - HTTP (80) - Inbound from anywhere (health checks)
  - SSH (22) - Inbound from VNet only
  - Dynatrace Agent (9999) - Inbound from anywhere
- **Internal Load Balancer** for OneAgent VMs
- **Public IP** for load balancer external access
- **User Defined Routes** for traffic routing
- **Network Interfaces** for each VM

### Software Installation
- **Dynatrace OneAgent** automatically installed and configured
- **Nginx** for health check endpoints
- **Monitoring tools** (htop, iotop, nethogs)
- **Custom health check script**

## Outputs

After deployment, this layer provides:
- VM information (names, IDs, private IPs)
- Load balancer details
- Network security group information
- Public IP address
- Deployment summary

## Health Checks

Each VM exposes a health check endpoint at:
```
http://<vm-private-ip>/health
```

Returns JSON status information about the OneAgent service.

## Security

- VMs are deployed in a dedicated subnet (10.0.1.0/24)
- SSH access restricted to VNet address space only
- Load balancer provides external access through public IP
- OneAgent communicates securely with Dynatrace SaaS

## Monitoring

- OneAgent automatically reports to Dynatrace environment
- VMs are tagged for easy identification
- Log rotation configured for OneAgent logs
- Health monitoring through nginx endpoints

## Dependencies

This layer **MUST** be deployed after the foundation layer is successfully deployed and available.
