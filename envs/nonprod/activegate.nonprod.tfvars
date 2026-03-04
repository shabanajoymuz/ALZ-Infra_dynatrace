# Non-Production Environment Configuration for Dynatrace ActiveGate

inputs = {

  log_analytics_workspace_name                = "law-mgmt-frc-01"
  log_analytics_workspace_resource_group_name = "rg-mgmt-core-frc-01"
  mgmt_subscription_id                        = "655d4e2e-f3f2-466d-b5ab-b73216d93fb2"
  conn_subscription_id                        = "87493626-db83-4ae1-95f9-6c41354ce8c7"
  key_vault_name                              = "kv-mgmt-core-frc-01"
  key_vault_rg                                = "rg-mgmt-core-frc-01"

  foundation = {
    virtual_network = {
      name                = "vnet-dynatrace-nonprod-frc-01"
      resource_group_name = "rg-dynatrace-net-nonprod-frc-01"
    }

    vm_rg = "rg-dynatrace-vm-nonprod-frc-01"

    activegate_subnet = {
      name = "snet-dynatrace-activegate-nonprod-frc-01"
    }
  }

  activegate = {
    vm_count                        = 1
    vm_size                         = "Standard_D4s_v6"
    vm_admin_username               = "dynnonprodadmin"
    dynatrace_environment_id        = "abc12345"
    dynatrace_api_token_secret_name = "dynatrace-api-token-nonprod"
    environment                     = "nonprod"
    location                        = "France Central"

    vm_os_disk_caching              = "ReadWrite"
    vm_os_disk_storage_account_type = "Standard_LRS"
    vm_os_disk_size_gb              = 128

    vm_source_image_publisher = "Canonical"
    vm_source_image_offer     = "0001-com-ubuntu-server-jammy"
    vm_source_image_sku       = "22_04-lts-gen2"
    vm_source_image_version   = "latest"

    udr_name         = "rt-activegate-nonprod-frc-01"
    nsg_name         = "nsg-activegate-nonprod-frc-01"
    lb_name          = "ilb-activegate-nonprod-frc-01"
    nic_name_prefix  = "nic-activegate-vm"
    vm_name_prefix   = "vmactnonprod"
    diag_name_prefix = "diag-activegate-nonprod-vm"

    vm_enable_aad_login    = true
    vm_secure_boot_enabled = true
    encryption_at_host_enabled = true

    vm_data_disks = [
      {
        name                 = "vmactnonprod-datadisk"
        size_gb              = 512
        storage_account_type = "Premium_LRS"
        create_option        = "Empty"
        source_resource_id   = null
        encryption_set_id    = null
        lun                  = 0
        caching              = "None"
      }
    ]

    enable_backup      = false
    enable_diagnostics = true
    metric_categories  = ["AllMetrics"]
    log_categories     = ["Syslog", "BootDiagnostics"]

    security_rules = {
      # Inbound: Custom
      "AllowSSH" = {
        priority                     = 100
        direction                    = "Inbound"
        access                       = "Allow"
        protocol                     = "Tcp"
        source_port_range            = "*"
        destination_port_range       = "22"
        source_address_prefix        = "10.0.1.0/26"
        destination_address_prefixes = ["10.10.0.0/29"]
      }

      # Outbound: Custom
      "AllowCidrBlockHTTPSOutbound" = {
        priority                     = 110
        direction                    = "Outbound"
        access                       = "Allow"
        protocol                     = "Tcp"
        source_port_range            = "*"
        destination_port_range       = "443"
        source_address_prefix        = "10.10.0.0/29"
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
        priority                     = 120
        direction                    = "Outbound"
        access                       = "Allow"
        protocol                     = "Tcp"
        source_port_range            = "*"
        destination_port_range       = "443"
        source_address_prefix        = "10.10.0.0/29"
        destination_address_prefix   = "Internet"
      }
    }

    udr_routes = {
      DefaultRoute = {
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.0.0.4"
      }
    }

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
