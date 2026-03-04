# Configure the Azure Provider
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    
    random = {
      source  = "hashicorp/random"
      version = "~> 3.1"
    }
    
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
  
  backend "azurerm" {
    # Backend configuration will be provided during terraform init
    # via backend config file or environment variables
  }
}

# Configure the AzureRM Provider
provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
    
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
    
    virtual_machine {
      delete_os_disk_on_deletion     = true
      skip_shutdown_and_force_delete = false
    }
    
    log_analytics_workspace {
      permanently_delete_on_destroy = true
    }
  }
}

# Configure the AzureRM Provider for Management Subscription
provider "azurerm" {
  alias           = "mgmt"
  subscription_id = var.inputs.mgmt_subscription_id
  // subscription_id = "bffb7cf3-e4c8-470b-9489-dd85cd5fd78d" // use this for sbx depployment 
  features {}
}

# Configure the AzureRM Provider for Hub/Connectivity Subscription
provider "azurerm" {
  alias           = "conn"
  subscription_id = var.inputs.conn_subscription_id
  // subscription_id = "bffb7cf3-e4c8-470b-9489-dd85cd5fd78d" // use this for sbx depployment 
  features {}
}


# Configure the Random Provider
provider "random" {
  # No specific configuration required
}

# Configure the TLS Provider
provider "tls" {
  # No specific configuration required
}
