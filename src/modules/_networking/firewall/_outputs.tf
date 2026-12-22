output "id" {
  value = azurerm_firewall.main.id
}

output "private_ip_address" {
  value = one([
    for config in azurerm_firewall.main.ip_configuration : config.private_ip_address
    if try(config.subnet_id, "") != ""
  ])
}
