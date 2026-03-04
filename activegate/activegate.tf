# UDR
module "activegate_udr" {
  // source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//networking/terraform-azure-udr"
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-udr?ref=main"
  udr_name                = var.inputs.activegate.udr_name
  udr_location            = var.inputs.activegate.location
  udr_resource_group_name = var.inputs.foundation.virtual_network.resource_group_name
  udr_routes              = var.inputs.activegate.udr_routes

  subnet_associations = {
    "activegate-subnet" = {
      subnet_id = data.azurerm_subnet.activegate_subnet.id
    }
  }

  udr_tags = var.inputs.activegate.tags
}

# NSG
module "activegate_nsg" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-nsg?ref=main"

  nsg_name            = var.inputs.activegate.nsg_name
  location            = var.inputs.activegate.location
  resource_group_name = var.inputs.foundation.virtual_network.resource_group_name
  security_rules      = var.inputs.activegate.security_rules
  subnet_id           = data.azurerm_subnet.activegate_subnet.id

  tags = var.inputs.activegate.tags
}

// # Load Balancer
module "activegate_load_balancer" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/ingress/terraform-azure-internal-lb?ref=main"
  count  = var.inputs.activegate.vm_count > 1 ? 1 : 0

  lb_name                = var.inputs.activegate.lb_name
  lb_location            = var.inputs.activegate.location
  lb_resource_group_name = var.inputs.foundation.virtual_network.resource_group_name
  lb_sku                 = "Standard"

  lb_frontend_ip_configurations = {
    "activegate-frontend" = {
      name                          = "activegate-frontend"
      subnet_id                     = data.azurerm_subnet.activegate_subnet.id
      private_ip_address            = cidrhost(data.azurerm_subnet.activegate_subnet.address_prefixes[0], -2)
      private_ip_address_allocation = "Static"
    }
  }

  lb_backend_address_pools = {
    "activegate-backend-pool" = {
      name = "activegate-backend-pool"
    }
  }

  lb_health_probes = {
    "activegate-health-probe" = {
      name                = "activegate-health-probe"
      protocol            = "Http"
      port                = 80
      request_path        = "/health"
      interval_in_seconds = 15
      number_of_probes    = 2
    }
  }

  lb_load_balancing_rules = {
    "activegate-lb-rule" = {
      name                           = "activegate-lb-rule"
      protocol                       = "Tcp"
      frontend_port                  = 80
      backend_port                   = 80
      frontend_ip_configuration_name = "activegate-frontend"
      backend_address_pool_names     = ["activegate-backend-pool"]
      probe_name                     = "activegate-health-probe"
      enable_floating_ip             = false
      idle_timeout_in_minutes        = 4
      load_distribution              = "Default"
    }
  }

  lb_tags = var.inputs.activegate.tags
}

module "activegate_network_interfaces" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-nic?ref=vmss"
  count  = var.inputs.activegate.vm_count

  nic_name                = "${var.inputs.activegate.vm_name_prefix}${format("%02d", count.index + 1)}-nic"
  nic_location            = var.inputs.activegate.location
  nic_resource_group_name = var.inputs.foundation.virtual_network.resource_group_name

  nic_ip_configurations = [
  {
    name                                           = "ipconfig1"
    subnet_id                                      = data.azurerm_subnet.activegate_subnet.id
    private_ip_address_allocation                  = "Dynamic"
    private_ip_address                             = null
    private_ip_address_version                     = "IPv4"
    public_ip_address_id                           = null
    primary                                        = true
    gateway_load_balancer_frontend_ip_configuration_id = null

    # CHANGED: attach only if ILB exists
    load_balancer_backend_address_pool_ids = local.lb_enabled ? [local.lb_backend_pool_id] : []
  }
  ]

  nic_tags = merge(var.inputs.activegate.tags, {
    Purpose = "activegate-vm${count.index + 1}"
    VM_Type = "activegate-linux"
  })
}

# Create Linux VMs for ActiveGate (configurable count)
module "activegate_vms" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/compute/terraform-azure-linux-vm?ref=main"
  count  = var.inputs.activegate.vm_count

  vm_name                = "${var.inputs.activegate.vm_name_prefix}${format("%02d", count.index + 1)}"
  vm_location            = var.inputs.activegate.location
  vm_resource_group_name = var.inputs.foundation.vm_rg
  vm_size                = var.inputs.activegate.vm_size
  vm_zone = local.zones_active ? element(var.inputs.activegate.vm_zones, count.index % length(var.inputs.activegate.vm_zones)) : null


  vm_admin_username                 = var.inputs.activegate.vm_admin_username
  // vm_admin_password                 = var.inputs.activegate.vm_admin_password
  vm_admin_password           = data.azurerm_key_vault_secret.dynnonprodadmin.value
  vm_disable_password_authentication = false

  vm_network_interface_ids = [module.activegate_network_interfaces[count.index].nic_id]

  vm_os_disk_caching                = var.inputs.activegate.vm_os_disk_caching
  vm_os_disk_storage_account_type   = var.inputs.activegate.vm_os_disk_storage_account_type
  vm_os_disk_size_gb                = var.inputs.activegate.vm_os_disk_size_gb

  vm_source_image_publisher = var.inputs.activegate.vm_source_image_publisher
  vm_source_image_offer     = var.inputs.activegate.vm_source_image_offer
  vm_source_image_sku       = var.inputs.activegate.vm_source_image_sku
  vm_source_image_version   = var.inputs.activegate.vm_source_image_version

  # Ensure unique disk names per VM
  vm_data_disks = [
    for disk in var.inputs.activegate.vm_data_disks : merge(disk, {
      lun  = disk.lun
      name = "${var.inputs.activegate.vm_name_prefix}${format("%02d", count.index + 1)}-datadisk"
    })
  ]
  vm_enable_aad_login          = var.inputs.activegate.vm_enable_aad_login
  vm_identity_type             = "SystemAssigned"
  vm_encryption_at_host_enabled = var.inputs.activegate.vm_secure_boot_enabled

  # vm_custom_data = base64encode(templatefile("${path.module}/scripts/dynatrace-install.sh", {
  #   dynatrace_environment_id = var.inputs.activegate.dynatrace_environment_id
  #   // dynatrace_api_token      = var.inputs.activegate.dynatrace_api_token
  #   vm_role                  = "activegate"
  # }))

  vm_tags = merge(var.inputs.activegate.tags, {
    Purpose  = "dynatrace-activegate"
    VM_Role  = "ActiveGate"
    OS_Type  = "Linux"
    VM_Index = count.index + 1
  })
 
}


// # Diagnostic settings configuration
// module "activegate_vm_diagnostic_settings" {
//   source                     = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/management/terraform-azure-diagnostics?ref=main"
//   count                      = var.inputs.activegate.vm_count
//   resource_name              = module.activegate_vms[count.index].vm_name
//   resource_id                = module.activegate_vms[count.index].vm_id
//   log_analytics_workspace_id = local.log_analytics_workspace_id
//   metric_categories_override = var.inputs.activegate.metric_categories
//   log_categories_override    = var.inputs.activegate.log_categories
//     tags = merge(var.inputs.activegate.tags, {
//     Purpose = "activegate-vm-diagnostics"
//   })
// }


