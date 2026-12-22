resource "azurerm_firewall_policy" "main" {
  name                = var.settings.name
  resource_group_name = local.resource_group_name
  location            = local.location
  tags                = local.tags

  sku                      = try(var.settings.sku, "Standard")
  threat_intelligence_mode = try(var.settings.threat_intelligence_mode, null)
  private_ip_ranges        = try(var.settings.private_ip_ranges, null)

  dynamic "dns" {
    for_each = can(var.settings.dns) ? [1] : []

    content {
      proxy_enabled = try(var.settings.dns.proxy_enabled, null)
      servers       = try(var.settings.dns.servers, null)
    }
  }
}

resource "azurerm_firewall_policy_rule_collection_group" "main" {
  for_each = try(var.settings.rule_collection_groups, {})

  name               = each.value.name
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = each.value.priority

  dynamic "application_rule_collection" {
    for_each = try(each.value.application_rule_collections, {})

    content {
      name     = application_rule_collection.value.name
      priority = application_rule_collection.value.priority
      action   = application_rule_collection.value.action

      dynamic "rule" {
        for_each = application_rule_collection.value.rules

        content {
          name                  = rule.value.name
          description           = try(rule.value.description, null)
          source_addresses      = rule.value.source_addresses
          destination_fqdns     = try(rule.value.destination_fqdns, null)
          destination_fqdn_tags = try(rule.value.destination_fqdn_tags, null)

          dynamic "protocols" {
            for_each = try(rule.value.protocols, {})

            content {
              type = protocols.value.type
              port = protocols.value.port
            }
          }
        }
      }
    }
  }

  dynamic "network_rule_collection" {
    for_each = try(each.value.network_rule_collections, {})

    content {
      name     = network_rule_collection.value.name
      priority = network_rule_collection.value.priority
      action   = network_rule_collection.value.action

      dynamic "rule" {
        for_each = network_rule_collection.value.rules

        content {
          name                  = rule.value.name
          description           = try(rule.value.description, null)
          protocols             = rule.value.protocols
          source_addresses      = rule.value.source_addresses
          destination_addresses = try(rule.value.destination_addresses, null)
          destination_fqdns     = try(rule.value.destination_fqdns, null)
          destination_ports     = rule.value.destination_ports
        }
      }
    }
  }

  dynamic "nat_rule_collection" {
    for_each = try(each.value.nat_rule_collections, {})

    content {
      name     = nat_rule_collection.value.name
      priority = nat_rule_collection.value.priority
      action   = "Dnat"

      dynamic "rule" {
        for_each = nat_rule_collection.value.rules

        content {
          name                = rule.value.name
          description         = try(rule.value.description, null)
          protocols           = rule.value.protocols
          source_addresses    = rule.value.source_addresses
          destination_address = rule.value.destination_address
          destination_ports   = rule.value.destination_ports
          translated_address  = rule.value.translated_address
          translated_port     = rule.value.translated_port
        }
      }
    }
  }
}
