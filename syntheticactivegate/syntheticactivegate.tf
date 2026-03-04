
# Create Network Security Group for Synthetic ActiveGate
module "syntheticactivegate_nsg" { 
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-nsg?ref=main"

  nsg_name            = var.inputs.syntheticactivegate.nsg_name
  location            = var.inputs.syntheticactivegate.location
  resource_group_name = var.inputs.foundation.virtual_network.resource_group_name
  security_rules      = var.inputs.syntheticactivegate.security_rules
  subnet_id           = data.azurerm_subnet.syntheticactivegate_subnet.id

  tags = var.inputs.syntheticactivegate.tags
}

# Create User Defined Route Table for Synthetic ActiveGate
module "syntheticactivegate_udr" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-udr?ref=main"

  udr_name                = var.inputs.syntheticactivegate.udr_name
  udr_location            = var.inputs.syntheticactivegate.location
  udr_resource_group_name = var.inputs.foundation.virtual_network.resource_group_name

  udr_routes = var.inputs.syntheticactivegate.udr_routes

  subnet_associations = {
    "syntheticactivegate-subnet" = {
      subnet_id = data.azurerm_subnet.syntheticactivegate_subnet.id
    }
  }

  udr_tags = var.inputs.syntheticactivegate.tags
}


# Create Internal Load Balancer for Synthetic ActiveGate
module "syntheticactivegate_load_balancer" { 
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/ingress/terraform-azure-internal-lb?ref=main"
  count  = var.inputs.syntheticactivegate.vm_count > 1 ? 1 : 0
  lb_name                = var.inputs.syntheticactivegate.lb_name
  lb_location            = var.inputs.syntheticactivegate.location
  lb_resource_group_name = var.inputs.foundation.virtual_network.resource_group_name
  lb_sku                 = "Standard"

  lb_frontend_ip_configurations = {
    "syntheticactivegate-frontend" = {
      name                          = "syntheticactivegate-frontend"
      subnet_id                     = data.azurerm_subnet.syntheticactivegate_subnet.id
      private_ip_address           = cidrhost(data.azurerm_subnet.syntheticactivegate_subnet.address_prefixes[0], -2)
      private_ip_address_allocation = "Static"
    }
  }

  lb_backend_address_pools = {
    "syntheticactivegate-backend-pool" = {
      name = "syntheticactivegate-backend-pool"
    }
  }

  lb_health_probes = {
    "syntheticactivegate-health-probe" = {
      name                = "syntheticactivegate-health-probe"
      protocol            = "Http"
      port                = 80
      request_path        = "/health"
      interval_in_seconds = 15
      number_of_probes    = 2
    }
  }

  lb_load_balancing_rules = {
    "syntheticactivegate-lb-rule" = {
      name                           = "syntheticactivegate-lb-rule"
      protocol                       = "Tcp"
      frontend_port                  = 80
      backend_port                   = 80
      frontend_ip_configuration_name = "syntheticactivegate-frontend"
      backend_address_pool_names     = ["syntheticactivegate-backend-pool"]
      probe_name                     = "syntheticactivegate-health-probe"
      enable_floating_ip             = false
      idle_timeout_in_minutes        = 4
      load_distribution              = "Default"
    }
  }

  lb_tags = var.inputs.syntheticactivegate.tags
}

# Create Network Interfaces for Synthetic ActiveGate VMs
module "syntheticactivegate_network_interfaces" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-nic?ref=main"
  count  = var.inputs.syntheticactivegate.vm_count

  nic_name                = "${var.inputs.syntheticactivegate.vm_name_prefix}${format("%02d", count.index + 1)}-nic"
  nic_location            = var.inputs.syntheticactivegate.location
  nic_resource_group_name = var.inputs.foundation.virtual_network.resource_group_name

  nic_ip_configurations = [
  {
    name                                           = "internal"
    subnet_id                                      = data.azurerm_subnet.syntheticactivegate_subnet.id
    private_ip_address_allocation                  = "Dynamic"  
    private_ip_address_version                     = "IPv4"  
    primary                                        = true     
  }
  ]

  nic_tags = merge(var.inputs.syntheticactivegate.tags, {
    Purpose = "syntheticactivegate-vm${count.index + 1}"
    VM_Type = "syntheticactivegate-windows"
  })
}

# Create Windows VMs for Synthetic ActiveGate (configurable count)
module "syntheticactivegate_vms" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/compute/terraform-azure-windows-vm?ref=main"

  count                  = var.inputs.syntheticactivegate.vm_count
  vm_name                = "${var.inputs.syntheticactivegate.vm_name_prefix}${format("%02d", count.index + 1)}"
  vm_location            = var.inputs.syntheticactivegate.location
  vm_resource_group_name = var.inputs.foundation.vm_rg
  vm_size                = var.inputs.syntheticactivegate.vm_size
  vm_zone                = local.zones_active ? element(var.inputs.syntheticactivegate.vm_zones, count.index % length(var.inputs.syntheticactivegate.vm_zones)) : null

  # VM credentials
  vm_admin_username      = var.inputs.syntheticactivegate.vm_admin_username
  vm_admin_password           = data.azurerm_key_vault_secret.dynnonprodadmin.value
  vm_license_type        = var.inputs.syntheticactivegate.vm_license_type

  # Host-level security
  vm_encryption_at_host_enabled = var.inputs.syntheticactivegate.encryption_at_host_enabled
  vm_secure_boot_enabled        = var.inputs.syntheticactivegate.vm_secure_boot_enabled

  # Networking
  vm_network_interface_ids = [module.syntheticactivegate_network_interfaces[count.index].nic_id]

  # OS Disk
  vm_os_disk_caching              = var.inputs.syntheticactivegate.vm_os_disk_caching
  vm_os_disk_storage_account_type = var.inputs.syntheticactivegate.vm_os_disk_storage_account_type
  vm_os_disk_size_gb              = var.inputs.syntheticactivegate.vm_os_disk_size_gb

  # Source image
  vm_source_image_publisher = var.inputs.syntheticactivegate.vm_source_image_publisher
  vm_source_image_offer     = var.inputs.syntheticactivegate.vm_source_image_offer
  vm_source_image_sku       = var.inputs.syntheticactivegate.vm_source_image_sku
  vm_source_image_version   = var.inputs.syntheticactivegate.vm_source_image_version

  # Identity & login
  vm_enable_aad_login = var.inputs.syntheticactivegate.vm_enable_aad_login
  vm_identity_type    = var.inputs.syntheticactivegate.vm_identity_type

    # Ensure unique disk names per VM
  vm_data_disks = [
  for disk in var.inputs.syntheticactivegate.vm_data_disks : merge(disk, {
    lun  = disk.lun
    name = "${var.inputs.syntheticactivegate.vm_name_prefix}${format("%02d", count.index + 1)}-datadisk"
  })
  ]

  # Tags
  vm_tags = merge(var.inputs.syntheticactivegate.tags, {
    Purpose  = "dynatrace-syntheticactivegate"
    VM_Role  = "SyntheticActiveGate"
    OS_Type  = "Windows"
    VM_Index = count.index + 1
  })
}

