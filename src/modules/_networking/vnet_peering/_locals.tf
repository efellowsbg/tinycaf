locals {
  # try() on a whole network is unknown while any of its subnets is, which would replace
  # the peerings, so each attribute is looked up on its own.
  vnet_left = {
    id = try(var.resources[
      try(var.settings.vnet_left_lz_key, var.client_config.landingzone_key)
    ].virtual_networks[var.settings.vnet_left_ref].id, null)
    name = try(var.resources[
      try(var.settings.vnet_left_lz_key, var.client_config.landingzone_key)
    ].virtual_networks[var.settings.vnet_left_ref].name, null)
    resource_group_name = try(var.resources[
      try(var.settings.vnet_left_lz_key, var.client_config.landingzone_key)
    ].virtual_networks[var.settings.vnet_left_ref].resource_group_name, null)
  }

  vnet_right = {
    id = try(var.resources[
      try(var.settings.vnet_right_lz_key, var.client_config.landingzone_key)
    ].virtual_networks[var.settings.vnet_right_ref].id, null)
    name = try(var.resources[
      try(var.settings.vnet_right_lz_key, var.client_config.landingzone_key)
    ].virtual_networks[var.settings.vnet_right_ref].name, null)
    resource_group_name = try(var.resources[
      try(var.settings.vnet_right_lz_key, var.client_config.landingzone_key)
    ].virtual_networks[var.settings.vnet_right_ref].resource_group_name, null)
  }


  direction = try(var.settings.direction, "<->")
  target    = local.direction == "target"
  source    = local.direction == "source"
  custom    = local.direction == "custom"

  # These use regex to simulate startswith/endswith
  peer_left_to_right = can(regex("->$", local.direction))
  peer_right_to_left = can(regex("^<-", local.direction))
}
