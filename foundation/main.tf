# Dynatrace VM setup - Shared Infrastructure
# ActiveGate and Synthetic ActiveGate deployments are defined separately


#------------------------------------------------------------
# Resource Groups
#------------------------------------------------------------
module "resource_group" {
  source   = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/management/terraform-azure-resourcegroup?ref=main"
  for_each = var.inputs.resource_groups

  name     = each.value.name
  location = each.value.location
  tags     = each.value.tags
}


#------------------------------------------------------------
# Virtual Network
#------------------------------------------------------------
module "virtual_network" {
  source              = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-virtualnetwork?ref=main"
  name                = var.inputs.virtualnetwork.name
  location            = module.resource_group[var.inputs.virtualnetwork.resourcekey].location
  resource_group_name = module.resource_group[var.inputs.virtualnetwork.resourcekey].name
  address_space       = var.inputs.virtualnetwork.address_space
  tags                = var.inputs.virtualnetwork.tags
}


#------------------------------------------------------------
# Subnets
#------------------------------------------------------------
module "activegate_subnet" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-subnet?ref=main"

  name                 = var.inputs.subnets.activegate.name
  virtual_network_name = module.virtual_network.name
  resource_group_name  = module.resource_group[var.inputs.virtualnetwork.resourcekey].name
  address_prefix       = var.inputs.subnets.activegate.address_prefix

  depends_on = [module.virtual_network]
}

module "syntheticactivegate_subnet" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-subnet?ref=main"

  name                 = var.inputs.subnets.syntheticactivegate.name
  virtual_network_name = module.virtual_network.name
  resource_group_name  = module.resource_group[var.inputs.virtualnetwork.resourcekey].name
  address_prefix       = var.inputs.subnets.syntheticactivegate.address_prefix

  depends_on = [module.virtual_network]
}

module "private_endpoint_subnet" {
  source = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-subnet?ref=main"

  name                 = var.inputs.subnets.private_endpoint.name
  virtual_network_name = module.virtual_network.name
  resource_group_name  = module.resource_group[var.inputs.virtualnetwork.resourcekey].name
  address_prefix       = var.inputs.subnets.private_endpoint.address_prefix

  depends_on = [module.virtual_network]
}


#------------------------------------------------------------
# Diagnostics
# Only supported on Virtual Network (not Subnets)
#------------------------------------------------------------
module "virtual_network_diagnostic_settings" {
  source                     = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/management/terraform-azure-diagnostics?ref=main"

  resource_name              = module.virtual_network.name
  resource_id                = module.virtual_network.id
  log_analytics_workspace_id = local.log_analytics_workspace_id
  metric_categories_override = var.inputs.virtualnetwork.metric_categories
  log_categories_override    = var.inputs.virtualnetwork.log_categories

  tags = merge(var.inputs.virtualnetwork.tags, {
    Purpose = "vnet-diagnostics"
  })
}

module "network_watcher" {
  source                              = "git::ssh://git@ssh.dev.azure.com/v3/2GTHR/ALZ-Infra/terraform-modules//modules/networking/terraform-azure-networkwatcher?ref=main"
  network_watcher_name                = var.inputs.network_watcher.name
  network_watcher_location            = module.resource_group[var.inputs.network_watcher.resourcekey].location
  network_watcher_resource_group_name = module.resource_group[var.inputs.network_watcher.resourcekey].name
  network_watcher_tags                = var.inputs.network_watcher.tags

  depends_on = [module.virtual_network]
}

