# Non-Production Environment Configuration for Dynatrace Foundation Layer

environment = "nonprod"
location    = "France Central"
log_analytics_workspace_name                = "law-mgmt-frc-01"
log_analytics_workspace_resource_group_name = "rg-mgmt-core-frc-01"
mgmt_subscription_id                        = "655d4e2e-f3f2-466d-b5ab-b73216d93fb2"

inputs = {
  
  # Resource Groups configuration
  resource_groups = {
    dynatrace_rg_vnet_nonprod_frc = {
      name     = "rg-dynatrace-net-nonprod-frc-01"
      location = "France Central"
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

    dynatrace_rg_vm_nonprod_frc = {
      name     = "rg-dynatrace-vm-nonprod-frc-01"
      location = "France Central"
      tags = {
        cloud-platform = "Azure"
        app-name       = "dynatrace"
        host-group     = "nonprod"
        environment    = "nonprod"
        owner          = "dynatrace"
        CostCenter     = "Not_Defined"
        Project        = "Not_Defined"
        service-type   = "vm"
        Role           = "virtualmachine"
      }
    }

    dynatrace_rg_networkwatcher_nonprod_frc = {
      name     = "rg-dynatrace-networkwatcher-frc-01"
      location = "France Central"
      tags = {
        cloud-platform = "Azure"
        app-name       = "dynatrace"
        host-group     = "nonprod"
        environment    = "nonprod"
        owner          = "dynatrace"
        CostCenter     = "Not_Defined"
        Project        = "Not_Defined"
        service-type   = "az-networkwatcher"
        Role           = "Network Watcher"
      }
    }
  }

  # Network Watcher config
  network_watcher = {
    name        = "network-watcher-dynatrace-frc-01"
    resourcekey = "dynatrace_rg_networkwatcher_nonprod_frc"
    tags = {
      cloud-platform = "Azure"
      app-name       = "dynatrace"
      host-group     = "nonprod"
      environment    = "nonprod"
      owner          = "dynatrace"
      CostCenter     = "Not_Defined"
      Project        = "Not_Defined"
      service-type   = "az-networkwatcher"
      Role           = "Network Watcher"
    }
  }

  # Virtual Network configuration
  virtualnetwork = {
    resourcekey   = "dynatrace_rg_vnet_nonprod_frc"
    name          = "vnet-dynatrace-nonprod-frc-01"
    address_space = ["10.10.0.0/27"]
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
    metric_categories = ["AllMetrics"]
    log_categories    = ["VMProtectionAlerts"]
  }

  # Subnets configuration
  subnets = {
    activegate = {
      name              = "snet-dynatrace-activegate-nonprod-frc-01"
      address_prefix    = "10.10.0.0/29"
      tags = {
        cloud-platform = "Azure"
        app-name       = "dynatrace"
        host-group     = "nonprod"
        environment    = "nonprod"
        owner          = "dynatrace"
        service-type   = "subnet"
        Role           = "activegate"
      }
      metric_categories = ["AllMetrics"]
      log_categories    = ["NetworkSecurityGroupEvent"]
    }

    syntheticactivegate = {
      name              = "snet-dynatrace-syntheticactivegate-nonprod-frc-01"
      address_prefix    = "10.10.0.8/29"
      tags = {
        cloud-platform = "Azure"
        app-name       = "dynatrace"
        host-group     = "nonprod"
        environment    = "nonprod"
        owner          = "dynatrace"
        service-type   = "subnet"
        Role           = "syntheticactivegate"
      }
      metric_categories = ["AllMetrics"]
      log_categories    = ["NetworkSecurityGroupEvent"]
    }

    private_endpoint = {
      name              = "snet-dynatrace-pe-nonprod-frc-01"
      address_prefix    = "10.10.0.16/29"
      tags = {
        cloud-platform = "Azure"
        app-name       = "dynatrace"
        host-group     = "nonprod"
        environment    = "nonprod"
        owner          = "dynatrace"
        service-type   = "subnet"
        Role           = "private-endpoint"
      }
      metric_categories = ["AllMetrics"]
      log_categories    = ["NetworkSecurityGroupEvent"]
    }
  }
}
