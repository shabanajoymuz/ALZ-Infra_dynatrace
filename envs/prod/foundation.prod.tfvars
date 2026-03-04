# Non-Production Environment Configuration for Dynatrace Foundation Layer
# This file contains sample values for development/testing environments

environment = "prod"
location    = "France Central"


inputs = {
  # Resource Groups configuration
  resource_groups = {
    "dynatrace_rg_vnet_prod_frc" = {
      name     = "rg-dynatrace-net-prod-frc-01"
      location = "France Central"
      tags = {
        Environment   = "prod"
        Purpose      = "dynatrace-monitoring"
        Team         = "platform"
        CostCenter   = "IT-Infrastructure"
        Owner        = "platform-team@company.com"
        Project      = "dynatrace-implementation"
        Backup       = "false"
        Monitoring   = "true"
      }
    }
      "dynatrace_rg_vm_nonprod_frc" = {
      name     = "rg-dynatrace-vm-prod-frc-01"
      location = "France Central"
      tags = {
        cloud-platform = "Azure"
        app-name       = "dynatrace"
        host-group     = "nonprod"
        environment    = "nonprod"
        owner          = "dynatrace"
        CostCenter     = "Not_Defined"
        Project        = "Not_Defined"
        service-type   = "vnet"
        Role           = "virtualnetwork"
      }
    }
  }

  # Virtual Network configuration
  virtualnetwork = {
    resourcekey   = "dynatrace_rg_vnet_prod_frc"
    name          = "vnet-dynatrace-prod-frc-01"
    address_space = ["10.10.0.32/27"]  #IP RANGE 10.10.0.32 – 10.10.0.63 - ip COUNT 32 IPs
    tags = {
      Environment = "prod"
      Purpose     = "dynatrace-network"
      CostCenter  = "IT-Infrastructure"
      Owner       = "platform-team@company.com"
    }
  }

  # Subnets configuration
  subnets = {
    activegate = {
      name           = "snet-dynatrace-activegate-prod-frc-01" 
      address_prefix = "10.10.0.32/29"  # ActiveGate prodsubnet
    }
    syntheticactivegate = {
      name           = "snet-dynatrace-syntheticactivegate-prod-frc-01"
      address_prefix = "10.10.0.40/29"  # Synthetic ActiveGate monitoring prodsubnet 
    }
    private_endpoint = {
      name           = "snet-dynatrace-pe-prod-frc-01"
      address_prefix = "10.10.0.48/29"  # Private endpoints prodsubnet
    }
  }
}
