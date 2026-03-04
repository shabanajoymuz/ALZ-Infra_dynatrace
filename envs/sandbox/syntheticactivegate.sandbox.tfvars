# Non-Production Environment Configuration for Dynatrace Synthetic ActiveGate
# This file contains sample values for development/testing environments

inputs = {
  # Foundation layer references (these should match outputs from foundation layer)
  foundation = {
    virtual_network = {
      name                = "vnet-dynatrace-sbx-frc-01"
      resource_group_name = "rg-dynatrace-net-sbx-frc-01"
    }

    core_rg = "rg-dynatrace-core-sbx-frc-01"

    syntheticactivegate_subnet = {
      name = "snet-dynatrace-syntheticactivegate-sbx-frc-01"
    }

    mgmt_foundation_tfstate = {
      resource_group_name  = "rg-sbx-devops-frc-01"
      storage_account_name = "devopsblobstsbx01"
      container_name       = "tfstatesbx"
      key                  = "lz-management/sandbox/foundation.tfstate"
    }

    # management_services = {
    #   log_analytics = {
    #     workspace_id       = "/subscriptions/bffb7cf3-e4c8-470b-9489-dd85cd5fd78d/resourceGroups/rg-mgmt-sbx-frc-01/providers/Microsoft.OperationalInsights/workspaces/law-mgmt-sbx-frc-01"
    #     workspace_name     = "law-mgmt-sbx-frc-01"
    #     primary_shared_key = "sample-key-sandbox"
    #   }
    #   recovery_services_vault = {
    #     vault_id   = "/subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-mgmt-sandbox-frc-01/providers/Microsoft.RecoveryServices/vaults/rsv-mgmt-sandbox-frc-01"
    #     vault_name = "rsv-mgmt-sandbox-frc-01"
    #   }
    #   key_vault = {
    #     vault_id   = "/subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-mgmt-sandbox-frc-01/providers/Microsoft.KeyVault/vaults/kv-mgmt-sandbox-frc-01"
    #     vault_name = "kv-mgmt-sandbox-frc-01"
    #     vault_uri  = "https://kv-mgmt-sandbox-frc-01.vault.azure.net/"
    #   }
    # }
  }

  # Synthetic ActiveGate VM configuration
  syntheticactivegate = {
    # vm_name           = "vm-synthetic"
    vm_count                 = 1  # Single instance for sandbox
    vm_size                  = "Standard_B2s"  # Smaller size for sandbox
    vm_admin_username        = "dtsynth"
    # Key Vault secret names for secure credential retrieval
    vm_admin_password_secret_name    = "vm-admin-password"
    dynatrace_environment_id         = "abc12345"  # Replace with your sandbox environment ID
    dynatrace_api_token_secret_name  = "dynatrace-api-token"
    environment              = "sandbox"
    location                 = "France central"
    vm_identity_type                 = "SystemAssigned"
    
    # Explicit resource names
    udr_name        = "rt-syntheticactivegate-sbx-frc-01"
    nsg_name        = "nsg-syntheticactivegate-sbx-frc-01"
    lb_name         = "ilb-syntheticactivegate-sbx-frc-01"
    nic_name_prefix = "nic-syntheticactivegate-vm"
    vm_name_prefix  = "sbxsynthvm01"
    avset_name      = "avset-syntheticactivegate-sbx-frc-01"
    diag_name_prefix= "diag-synthetic-vm"
    
    # Backup configuration
    enable_backup = false  # Disabled for sandbox
    # backup_policy_name = "DefaultPolicy"
    
    # Diagnostics configuration
    enable_diagnostics = true


    # Network Security Group rules
    security_rules = {
      "AllowSSH" = {
        priority                   = 1000
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "10.1.0.0/16"  # Restrict to VNet
        destination_address_prefix = "*"
      }
      "AllowHTTP" = {
        priority                   = 1001
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "*"
      }
      "AllowHTTPS" = {
        priority                   = 1002
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "*"
      }
      "AllowDynatraceSynthetic" = {
        priority                   = 1003
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "9999"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "*"
      }
    }

    # User Defined Routes
    udr_routes = {
      "default_route" = {
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.0.0.0"  # firewall address will come here
      }
    }

    tags = {
      Environment  = "sandbox"
      Purpose      = "dynatrace-syntheticactivegate"
      Team         = "platform"
      CostCenter   = "IT-Infrastructure"
      Owner        = "platform-team@company.com"
      Project      = "dynatrace-implementation"
      Backup       = "false"
      Monitoring   = "true"
      Criticality  = "low"
    }
  }
}
