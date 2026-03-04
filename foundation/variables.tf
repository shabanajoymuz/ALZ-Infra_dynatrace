#------------------------------------------------------------
# Environment-level variables
#------------------------------------------------------------
variable "environment" {
  description = "Deployment environment name (e.g. dev, nonprod, prod)"
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "France Central"
}

variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  type        = string
}

variable "log_analytics_workspace_resource_group_name" {
  description = "Resource group name of the Log Analytics Workspace"
  type        = string
}

variable "mgmt_subscription_id" {
  description = "Management subscription ID"
  type        = string
}


#------------------------------------------------------------
# Inputs - Foundation resources
#------------------------------------------------------------
variable "inputs" {
  description = "Input configuration for Dynatrace foundation resources"

  type = object({

    # Resource Groups
    resource_groups = map(object({
      name     = string
      location = string
      tags     = map(string)
    }))

    # Virtual Network
    virtualnetwork = object({
      resourcekey       = string
      name              = string
      address_space     = list(string)
      tags              = map(string)
      metric_categories = optional(list(string), [])
      log_categories    = optional(list(string), [])
    })

    network_watcher = optional(object({
      name        = string
      resourcekey = string
      tags        = map(string)
    }))

    # Subnets (map-based for scalability)
    subnets = map(object({
      name              = string
      address_prefix    = string
      tags              = optional(map(string), {})
      metric_categories = optional(list(string), [])
      log_categories    = optional(list(string), [])
    }))
  })

  #------------------------------------------------------------
  # Default values (prod sample) - override via *.tfvars
  #------------------------------------------------------------
  default = {
    resource_groups = {
      dynatrace_rg_prod_frc = {
        name     = "rg-dynatrace-prod-frc-01"
        location = "France Central"
        tags = {
          Environment = "prod"
          Purpose     = "dynatrace-monitoring"
          Team        = "platform"
        }
      }
    }

    virtualnetwork = {
      resourcekey   = "dynatrace_rg_prod_frc"
      name          = "vnet-dynatrace-prod-frc-01"
      address_space = ["10.10.0.0/24"]
      tags = {
        Environment = "prod"
        Purpose     = "dynatrace-monitoring"
      }
      metric_categories = ["AllMetrics"]
      log_categories    = ["VMProtectionAlerts"]
    }
    network_watcher = {
      name        = "NetworkWatcher-dynatrace-prod-frc-01"
      resourcekey = "dynatrace_rg_prod_frc"
      tags = {
        Environment = "prod"
        Purpose     = "network-monitoring"
      }
    }

    subnets = {
      activegate = {
        name              = "snet-dynatrace-activegate-prod-frc-01"
        address_prefix    = "10.10.0.32/29"
        tags = {
          Environment = "prod"
          Purpose     = "dynatrace-activegate"
        }
        metric_categories = ["AllMetrics"]
        log_categories    = ["NetworkSecurityGroupEvent"]
      }

      syntheticactivegate = {
        name              = "snet-dynatrace-syntheticactivegate-prod-frc-01"
        address_prefix    = "10.10.0.40/29"
        tags = {
          Environment = "prod"
          Purpose     = "dynatrace-synthetic"
        }
        metric_categories = ["AllMetrics"]
        log_categories    = ["NetworkSecurityGroupEvent"]
      }

      private_endpoint = {
        name              = "snet-dynatrace-pe-prod-frc-01"
        address_prefix    = "10.10.0.48/29"
        tags = {
          Environment = "prod"
          Purpose     = "private-endpoint"
        }
        metric_categories = ["AllMetrics"]
        log_categories    = ["NetworkSecurityGroupEvent"]
      }
    }
  }
}
