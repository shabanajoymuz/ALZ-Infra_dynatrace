# Non-Production Environment Configuration for Dynatrace Synthetic ActiveGate
# This file contains sample values for development/testing environments

inputs = {

  mgmt_subscription_id  = "655d4e2e-f3f2-466d-b5ab-b73216d93fb2"
  conn_subscription_id  = "87493626-db83-4ae1-95f9-6c41354ce8c7"
  log_analytics_workspace_name                = "law-mgmt-frc-01"
  log_analytics_workspace_resource_group_name = "rg-mgmt-core-frc-01"
  key_vault_name = "kv-mgmt-core-frc-01"
  key_vault_rg ="rg-mgmt-core-frc-01"
  

  # Foundation Layer References
  foundation = {
    virtual_network = {
      name                = "vnet-dynatrace-nonprod-frc-01"
      resource_group_name = "rg-dynatrace-net-nonprod-frc-01"
    }

    vm_rg = "rg-dynatrace-vm-nonprod-frc-01"

    syntheticactivegate_subnet = {
      name = "snet-dynatrace-syntheticactivegate-nonprod-frc-01"
    }
  }

  # Synthetic ActiveGate VM Configuration
  syntheticactivegate = {
    environment               = "nonprod"
    location                  = "France central"
    vm_count                  = 1
    vm_size                   = "Standard_D4s_v6"
    vm_admin_username         = "dynnonprodadmin"
    dynatrace_environment_id  = "abc12345"
    dynatrace_api_token_secret_name = "dynatrace-api-token"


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

    # Identity and Login
    vm_enable_aad_login = true
    vm_identity_type    = "SystemAssigned"
    vm_secure_boot_enabled = false
    # Naming Conventions
    diag_name_prefix = "diag-syntheticactivegate-nonprod-vm"
    nic_name_prefix  = "nic-syntheticactivegate-vm"
    vm_name_prefix   = "vmsynnonprod"
    nsg_name         = "nsg-syntheticactivegate-nonprod-frc-01"
    udr_name         = "rt-syntheticactivegate-nonprod-frc-01"
    lb_name          = "ilb-syntheticactivegate-nonprod-frc-01"
    encryption_at_host_enabled       = true
    enable_backup      = false
    enable_diagnostics = true
    metric_categories = ["AllMetrics"]
    log_categories    = []

    # Data Disk(s)
    vm_data_disks = [
      {
        name                 = "vmsynnonprod-datadisk"
        size_gb              = 512
        storage_account_type = "Premium_LRS"
        create_option        = "Empty"
        source_resource_id   = null
        encryption_set_id    = null
        lun                  = 0
        caching              = "None"
      }
    ]

    # NSG Security Rules
security_rules = {
  "AllowRDP" = {
    priority                     = 100
    direction                    = "Inbound"
    access                       = "Allow"
    protocol                     = "Tcp"
    source_port_range            = "*"
    destination_port_range       = "3389"
    source_address_prefix        = "10.0.1.0/26"
    destination_address_prefix   = "10.10.0.8/29"
  }

  "AllowCidrBlockHTTPSOutbound" = {
    priority                     = 110
    direction                    = "Outbound"
    access                       = "Allow"
    protocol                     = "Tcp"
    source_port_range            = "*"
    destination_port_range       = "443"
    source_address_prefix        = "10.10.0.8/29"
    destination_address_prefixes = [
      "34.252.148.202",
      "63.33.26.72",
      "52.215.240.186",
      "52.31.218.26",
      "54.74.128.227",
      "52.48.216.183"
    ]
  }

  "AllowCidrBlockHTTPSOutbound_" = {
    priority                   = 120
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "10.10.0.8/29"
    destination_address_prefix = "Internet"
  }
}

    # User Defined Routes
    udr_routes = {
      "default_route" = {
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.0.0.4"
      }
    }

    # Tags
    tags = {
      Environment  = "nonprod"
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
