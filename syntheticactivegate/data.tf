
# Data sources to retrieve foundation layer resources
data "azurerm_subnet" "syntheticactivegate_subnet" {
  name                 = var.inputs.foundation.syntheticactivegate_subnet.name
  virtual_network_name = var.inputs.foundation.virtual_network.name
  resource_group_name  = var.inputs.foundation.virtual_network.resource_group_name
}

data "azurerm_virtual_network" "foundation_vnet" {
  name                = var.inputs.foundation.virtual_network.name
  resource_group_name = var.inputs.foundation.virtual_network.resource_group_name
}

data "azurerm_resource_group" "vm_rg" {
  name = var.inputs.foundation.vm_rg
}

data "azurerm_log_analytics_workspace" "log_analytics_workspace" {
  name                = var.inputs.log_analytics_workspace_name
  resource_group_name = var.inputs.log_analytics_workspace_resource_group_name
  provider            = azurerm.mgmt
}

#dynatrace secrect is placed in this keyvault
data "azurerm_key_vault" "mgmt_kv" {
  name                = var.inputs.key_vault_name
  resource_group_name = var.inputs.key_vault_rg
  provider            = azurerm.mgmt
}


# Fetch Dynatrace secret name login from Key Vault
data "azurerm_key_vault_secret" "dynnonprodadmin" {
  name         = "dynnonprodadmin" # change this to your actual secret name
  key_vault_id = data.azurerm_key_vault.mgmt_kv.id
  provider            = azurerm.mgmt
}


// data "azurerm_key_vault_secret" "dynatrace_api_token" {
//   name         = var.inputs.syntheticactivegate.dynatrace_api_token_secret_name
//   key_vault_id = var.inputs.foundation.management_services.key_vault.vault_id
// }

# Data sources for management services
// data "azurerm_log_analytics_workspace" "mgmt_log_analytics" {
//   provider            = azurerm.mgmt
//   name                = var.inputs.foundation.management_services.log_analytics.workspace_name
//   resource_group_name = "rg-mgmt-core-sbx-frc-01"
//   // resource_group_name = split("/", var.inputs.foundation.management_services.log_analytics.workspace_id)[4]
// }

// data "azurerm_recovery_services_vault" "mgmt_rsv" {
//   name                = var.inputs.foundation.management_services.recovery_services_vault.vault_name
//   resource_group_name = split("/", var.inputs.foundation.management_services.recovery_services_vault.vault_id)[4]
// }
