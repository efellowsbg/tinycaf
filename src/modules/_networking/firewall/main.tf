resource "azurerm_firewall" "main" {
  name                = var.settings.name
  resource_group_name = local.resource_group_name
  location            = local.location
  tags                = local.tags

  sku_name           = try(var.settings.sku_name, "AZFW_VNet")
  sku_tier           = try(var.settings.sku_tier, "Standard")
  firewall_policy_id = local.firewall_policy_id
  zones              = try(var.settings.zones, null)

  dynamic "ip_configuration" {
    for_each = local.ip_configurations

    content {
      name                 = ip_configuration.value.name
      subnet_id            = ip_configuration.value.subnet_id
      public_ip_address_id = ip_configuration.value.public_ip_address_id
    }
  }

  dynamic "timeouts" {
    for_each = can(var.settings.timeouts) ? [1] : []

    content {
      read   = try(var.settings.timeouts.read, null)
      create = try(var.settings.timeouts.create, null)
      update = try(var.settings.timeouts.update, null)
      delete = try(var.settings.timeouts.delete, null)
    }
  }
}
