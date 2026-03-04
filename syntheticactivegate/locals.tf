locals {
  lb_enabled   = var.inputs.syntheticactivegate.vm_count > 1
  zones_active = local.lb_enabled && length(var.inputs.syntheticactivegate.vm_zones) > 0
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.log_analytics_workspace.id

  # NEW: safe handle to the backend pool id when ILB is enabled
  lb_backend_pool_id = local.lb_enabled ? module.syntheticactivegate_load_balancer[0].lb_backend_address_pools["syntheticactivegate-backend-pool"].id : null
}