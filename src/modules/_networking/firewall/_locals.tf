locals {
  resource_group = var.resources[
    try(var.settings.lz_key, var.client_config.landingzone_key)
  ].resource_groups[var.settings.resource_group_ref]
  resource_group_name = local.resource_group.name
  location            = local.resource_group.location

  firewall_policy_id = can(var.settings.firewall_policy_ref) ? var.resources[
    try(var.settings.firewall_policy_lz_key, var.client_config.landingzone_key)
  ].firewall_policies[var.settings.firewall_policy_ref].id : null

  # Azure accepts a subnet on one ip_configuration only; the others just add public IPs.
  ip_configurations = {
    for key, config in var.settings.ip_configurations : key => {
      name = config.name
      subnet_id = can(config.subnet_ref) ? var.resources[
        try(config.subnet_lz_key, var.client_config.landingzone_key)
        ].virtual_networks[
        split("/", config.subnet_ref)[0]
        ].subnets[
        split("/", config.subnet_ref)[1]
      ].id : null
      public_ip_address_id = var.resources[
        try(config.pip_lz_key, var.client_config.landingzone_key)
      ].public_ips[config.public_ip_address_ref].id
    }
  }

  tags = merge(
    var.global_settings.tags,
    var.global_settings.inherit_resource_group_tags ? local.resource_group.tags : {},
    try(var.settings.tags, {})
  )
}
