# Non-Production Environment Configuration for Dynatrace Foundation Layer
# This file contains sample values for development/testing environments

environment = "sandbox"
location    = "France Central"

inputs = {
  # Resource Groups configuration
  resource_groups = {
    "dynatrace_rg_vnet_sbx_frc" = {
      name     = "rg-dynatrace-net-sbx-frc-01"
      location = "France Central"
      tags = {
        Environment   = "sandbox"
        Purpose       = "dynatrace-monitoring"
        Team          = "platform"
        CostCenter    = "IT-Infrastructure"
        Owner         = "platform-team@company.com"
        Project       = "dynatrace-implementation"
        Backup        = "false"
        Monitoring    = "true"
      }
    }

    "dynatrace_rg_core_sbx_frc" = {
      name     = "rg-dynatrace-core-sbx-frc-01"
      location = "France Central"
      tags = {
        Environment   = "sandbox"
        Purpose       = "dynatrace-monitoring"
        Team          = "platform"
        CostCenter    = "IT-Infrastructure"
        Owner         = "platform-team@company.com"
        Project       = "dynatrace-implementation"
        Backup        = "false"
        Monitoring    = "true"
      }
    }
  }

  # Virtual Network configuration
  virtualnetwork = {
    resourcekey   = "dynatrace_rg_vnet_sbx_frc"
    name          = "vnet-dynatrace-sbx-frc-01"
    address_space = ["10.2.1.0/25"]  # Adjusted to match your VNET range
    tags = {
      Environment = "sandbox"
      Purpose     = "dynatrace-network"
      CostCenter  = "IT-Infrastructure"
      Owner       = "platform-team@company.com"
    }
  }

  # Subnets configuration
  subnets = {
    activegate = {
      name           = "snet-dynatrace-activegate-sbx-frc-01" 
      address_prefix = "10.2.1.0/27"  # ActiveGate subnet
    }
    syntheticactivegate = {
      name           = "snet-dynatrace-syntheticactivegate-sbx-frc-01"
      address_prefix = "10.2.1.32/27"  # Synthetic ActiveGate monitoring subnet
    }
    private_endpoint = {
      name           = "snet-dynatrace-pe-sbx-frc-01"
      address_prefix = "10.2.1.64/27"  # Private endpoints subnet
    }
  }
}
