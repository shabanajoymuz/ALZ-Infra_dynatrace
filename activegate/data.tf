# Data sources to retrieve foundation layer resources (in hub/connectivity subscription)
data "azurerm_subnet" "activegate_subnet" {  
  name                 = var.inputs.foundation.activegate_subnet.name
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


// # Fetch Dynatrace secret name login from Key Vault
data "azurerm_key_vault_secret" "dynnonprodadmin" {
  name         = "dynnonprodadmin" # change this to your actual secret name
  key_vault_id = data.azurerm_key_vault.mgmt_kv.id
  provider            = azurerm.mgmt
}



