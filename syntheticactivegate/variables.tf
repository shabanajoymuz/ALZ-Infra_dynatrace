variable "inputs" {
  description = "Input configuration for Synthetic ActiveGate layer."

  type = object({
    mgmt_subscription_id                        = string
    conn_subscription_id                        = string
    log_analytics_workspace_name                = string
    log_analytics_workspace_resource_group_name = string
    key_vault_name                              = string
    key_vault_rg                                = string

    # ---------- Foundation references ----------
    foundation = object({
      virtual_network = object({
        name                = string
        resource_group_name = string
      })
      syntheticactivegate_subnet = object({
        name = string
      })
      vm_rg = string

    })

    # ---------- Synthetic ActiveGate config ----------
    syntheticactivegate = object({
      # Names / prefixes consumed by modules
      nsg_name         = string
      udr_name         = string
      lb_name          = string
      nic_name_prefix  = string
      vm_name_prefix   = string
      diag_name_prefix = string

      # Core deployment settings
      vm_count                         = number
      vm_size                          = string
      vm_admin_username                = string
      // vm_admin_password                = string
      // dynatrace_environment_id        = string
      // dynatrace_api_token_secret_name = string
      environment                      = string
      location                         = string
      vm_zones = optional(list(string), [])      
      encryption_at_host_enabled       = bool

      # OS Disk Settings
      vm_os_disk_caching              = string
      vm_os_disk_storage_account_type = string
      vm_os_disk_size_gb              = number

      # VM Image Settings
      vm_source_image_publisher = string
      vm_source_image_offer     = string
      vm_source_image_sku       = string
      vm_source_image_version   = string
      vm_license_type            = optional(string, "None")

      # VM Identity & AAD login
      vm_enable_aad_login    = bool
      vm_identity_type       = string
      vm_secure_boot_enabled = bool

      # Optional data disks
      vm_data_disks = optional(list(object({
        name                 = string
        size_gb              = number
        storage_account_type = string
        create_option        = string
        source_resource_id   = string
        encryption_set_id    = string
        lun                  = number
        caching              = string
      })))

      # Backup / diagnostics toggles
      enable_backup      = bool
      backup_policy_name = optional(string, "DefaultPolicy")
      enable_diagnostics = bool
      metric_categories = list(string)
      log_categories    = list(string)

      # NSG rules map
      security_rules = map(object({
        priority                      = number
        direction                     = string
        access                        = string
        protocol                      = string
        source_port_range             = string
        destination_port_range        = string
        source_address_prefix         = string
        destination_address_prefix    = optional(string)
        destination_address_prefixes  = optional(list(string))
      }))

      # Route table entries
      udr_routes = map(object({
        address_prefix         = string
        next_hop_type          = string
        next_hop_in_ip_address = optional(string)
      }))

      # Tags
      tags = map(string)
    })
  })
}
