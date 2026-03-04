# Non-Production Environment Configuration for Dynatrace ActiveGate
# Sample values for sandbox / development environments

inputs = {
  # Foundation layer references (these should match outputs from foundation layer)
  foundation = {
    virtual_network = {
      name                = "vnet-dynatrace-sbx-frc-01"
      resource_group_name = "rg-dynatrace-net-sbx-frc-01"
    }

    core_rg = "rg-dynatrace-core-sbx-frc-01"

    activegate_subnet = {
      name = "snet-dynatrace-activegate-sbx-frc-01"
    }
    
    
    mgmt_foundation_tfstate = {
      resource_group_name  = "rg-sbx-devops-frc-01"
      storage_account_name = "devopsblobstsbx01"
      container_name       = "tfstatesbx"
      key                  = "lz-management/sandbox/foundation.tfstate"
    }
      // recovery_services_vault = {
      //   vault_id   = "/subscriptions/mgmt-sub-id/resourceGroups/rg-management-sandbox-frc-01/providers/Microsoft.RecoveryServices/vaults/rsv-management-sandbox-frc-01"
      //   vault_name = "rsv-management-sandbox-frc-01"
      // }
      // key_vault = {
      //   vault_id   = "/subscriptions/mgmt-sub-id/resourceGroups/rg-management-sandbox-frc-01/providers/Microsoft.KeyVault/vaults/kv-management-sandbox-frc"
      //   vault_name = "kv-management-sandbox-frc"
      //   vault_uri  = "https://kv-management-sandbox-frc.vault.azure.net/"
      // }
    }
  }

  # ----------------------------------------------------------
  # ActiveGate configuration (names passed directly to modules)
  # ----------------------------------------------------------
  activegate = {
    vm_count                        = 1                              # reduced for sandbox
    vm_size                         = "Standard_B2s"
    vm_admin_username               = "dtadmin"
    vm_admin_password_secret_name   = "activegate-vm-admin-password" # Key Vault secret name
    dynatrace_environment_id        = "abc12345"                     # replace with real sandbox env ID
    dynatrace_api_token_secret_name = "dynatrace-api-token-sandbox"  # Key Vault secret name
    environment                     = "sandbox"
    location                        = "France Central"

    # Explicit resource names (no string gymnastics in modules)
    udr_name        = "rt-activegate-sbx-frc-01"
    nsg_name        = "nsg-activegate-sbx-frc-01"
    lb_name         = "ilb-activegate-sbx-frc-01"
    nic_name_prefix = "nic-activegate-vm"
    vm_name_prefix  = "sbxactivevm01"
    avset_name      = "avset-activegate-sandbox-frc-01"
    diag_name_prefix= "diag-activegate-vm"

    # Enable/disable features
    enable_backup      = false
    // backup_policy_name = "DefaultPolicy"
    enable_diagnostics = true   # <--- Enables VM Diagnostics

    # NSG rules
    security_rules = {
      AllowToActiveGate = {   # renamed from AllowOneAgentToActiveGate
        priority                   = 1000
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "9999"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "*"
      }
      AllowSyntheticAgentsToActiveGate = {
        priority                   = 1001
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "*"
      }
      AllowActiveGateCustomHTTPS = {
        priority                   = 1002
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "8443"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "*"
      }
      AllowSyntheticHTTP = {
        priority                   = 1003
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "*"
      }
      AllowSSHAdmin = {
        priority                   = 1004
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "VirtualNetwork"  # restrict to sandbox VNet range
        destination_address_prefix = "*"
      }
      # Outbound Rules - ActiveGate → External Systems
      AllowDynatraceSaaS = {
        priority                   = 2000
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "*"
        destination_address_prefix = "Internet"
      }
      AllowDNSResolution = {
        priority                   = 2001
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Udp"
        source_port_range          = "*"
        destination_port_range     = "53"
        source_address_prefix      = "*"
        destination_address_prefix = "Internet"
      }
      AllowNTPSync = {
        priority                   = 2002
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Udp"
        source_port_range          = "*"
        destination_port_range     = "123"
        source_address_prefix      = "*"
        destination_address_prefix = "Internet"
      }
      AllowSyntheticMonitoringHTTP = {
        priority                   = 2003
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "*"
        destination_address_prefix = "Internet"
      }
      AllowSyntheticMonitoringHTTPS = {
        priority                   = 2004
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "*"
        destination_address_prefix = "Internet"
      }
    }

    # UDR routes (passed directly)
    udr_routes = {
      DefaultRoute = {
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.0.0.0"  # firewall address will come here
      }
    }

    tags = {
      Environment  = "sandbox"
      Purpose      = "dynatrace-activegate"
      Team         = "platform"
      CostCenter   = "IT-Infrastructure-sandbox"
      Owner        = "platform-team@company.com"
      Project      = "dynatrace-implementation"
      Backup       = "false"
      Monitoring   = "true"
      Criticality  = "low"
    }
  }
}
