resource "azurerm_monitor_diagnostic_setting" "main" {
  name                       = var.settings.name
  target_resource_id         = local.target_resource_id
  log_analytics_workspace_id = try(local.log_analytics_workspace_id, null)
  storage_account_id         = try(local.storage_account_id, null)
  dynamic "enabled_log" {
    for_each = try(var.settings.logs, {})
    content {
      category = enabled_log.value.category
    }
  }
  dynamic "enabled_metric" {
    for_each = try(var.settings.metrics, {})
    content {
      category = enabled_metric.value.category
    }
  }
}
