# Production Environment Configuration for Dynatrace Synthetic ActiveGate
# This file contains sample values for production environment

inputs = {
  # Foundation layer references (these should match outputs from foundation layer)
  log_analytics_workspace_name                = "law-mgmt-frc-01"
  log_analytics_workspace_resource_group_name = "rg-mgmt-core-frc-01"
  mgmt_subscription_id                        = "655d4e2e-f3f2-466d-b5ab-b73216d93fb2"
  conn_subscription_id                        = "87493626-db83-4ae1-95f9-6c41354ce8c7"
  key_vault_name = "kv-mgmt-core-frc-01"
  key_vault_rg ="rg-mgmt-core-frc-01"

  foundation = {
    virtual_network = {
      name                = "vnet-dynatrace-prod-frc-01"
      resource_group_name = "rg-dynatrace-net-prod-frc-01"
    }

    vm_rg = "rg-dynatrace-vm-prod-frc-01"

    syntheticactivegate_subnet = {
      name = "snet-dynatrace-syntheticactivegate-prod-frc-01"
    }

  }

  # Synthetic ActiveGate VM configuration
  syntheticactivegate = {
    vm_count                       = 2  # Multiple instances for high availability
    vm_size                        = "Standard_D2s_v3"
    vm_admin_username              = "synthprodadmin"
    vm_admin_password              = "P@123456789word"
    // dynatrace_environment_id        = "xyz98765"  # Replace with your prod environment ID
    // dynatrace_api_token_secret_name = "dynatrace-api-token"
    environment                     = "prod"
    location                        = "France Central"

    # Required VM settings
    vm_identity_type                 = "SystemAssigned"
    vm_enable_aad_login              = true
    vm_secure_boot_enabled           = false
    encryption_at_host_enabled       = false

    # OS Disk Configuration
    vm_os_disk_caching              = "ReadWrite"
    vm_os_disk_storage_account_type = "Premium_LRS"
    vm_os_disk_size_gb              = 128

    # OS Image Configuration
    vm_source_image_publisher = "MicrosoftWindowsServer"
    vm_source_image_offer     = "WindowsServer"
    vm_source_image_sku       = "2022-datacenter-azure-edition"
    vm_source_image_version   = "latest"
    vm_license_type = "Windows_Client"
    
    # Networking & naming
    udr_name         = "rt-synthetic-prod-frc-01"
    nsg_name         = "nsg-synthetic-prod-frc-01"
    lb_name          = "ilb-synthetic-prod-frc-01"
    nic_name_prefix  = "nic-synthetic-vm"
    vm_name_prefix   = "vmsynthprod"
    // diag_name_prefix = "diag-synthetic-prod-vm"

    # Availability Zones
    vm_zones = ["1", "2"]

    # Data disks
    vm_data_disks = [
      {
        name                 = "vmsynthprod-datadisk"
        size_gb              = 512
        storage_account_type = "Premium_LRS"
        create_option        = "Empty"
        source_resource_id   = null
        encryption_set_id    = null
        lun                  = 0
        caching              = "None"
      }
    ]

    # Backup configuration
    enable_backup      = true
    backup_policy_name = "DefaultPolicy"

    # Diagnostics configuration
    enable_diagnostics = true

    # NSG rules map
    security_rules = {
      "AllowSSH" = {
        priority                   = 1000
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "10.0.0.0/16"  # Restrict to VNet only
        destination_address_prefix = "*"
      }
      "AllowHTTPProbe" = {
        priority                   = 1001
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "AzureLoadBalancer"
        destination_address_prefix = "*"
      }
      "AllowHTTP" = {
        priority                   = 1001
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
      "AllowHTTPS" = {
        priority                   = 1002
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
      "AllowDynatraceSynthetic" = {
        priority                   = 1003
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "9999"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
      "AllowSyntheticMonitoring" = {
        priority                   = 1004
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "8443"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
    }

    udr_routes = {
      DefaultRoute = {
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.0.0.0" // replace with firewall
      }
    }

    # Tags
    tags = {
      Environment   = "prod"
      Purpose       = "dynatrace-syntheticactivegate"
      Team          = "platform"
      CostCenter    = "IT-Infrastructure"
      Owner         = "platform-team@company.com"
      Backup        = "true"
      Monitoring    = "true"
      Compliance    = "required"
      BusinessUnit  = "enterprise-monitoring"
    }
  }
}
