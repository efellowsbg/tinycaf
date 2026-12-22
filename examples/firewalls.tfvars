firewalls = {
  fw_hub = {
    name                = "afw-hub-dv-ne-01"
    resource_group_ref  = "rg_test"
    firewall_policy_ref = "fwp_hub"
    zones               = ["1", "2", "3"]
    ip_configurations = {
      conf_01 = {
        name                  = "default"
        subnet_ref            = "vnet_hub/snet_firewall"
        public_ip_address_ref = "pip_firewall"
      }
    }
  }
}

firewall_policies = {
  fwp_hub = {
    name                     = "afwp-hub-dv-ne-01"
    resource_group_ref       = "rg_test"
    threat_intelligence_mode = "Deny"
    dns = {
      proxy_enabled = true
    }
    rule_collection_groups = {
      egress = {
        name     = "egress"
        priority = 500
        application_rule_collections = {
          allow_web = {
            name     = "allow-web"
            priority = 200
            action   = "Allow"
            rules = {
              aks = {
                name                  = "aks-required"
                source_addresses      = ["10.10.0.0/16"]
                destination_fqdn_tags = ["AzureKubernetesService"]
                protocols = {
                  https = { type = "Https", port = 443 }
                }
              }
              github = {
                name              = "github"
                source_addresses  = ["10.10.0.0/16"]
                destination_fqdns = ["github.com"]
                protocols = {
                  https = { type = "Https", port = 443 }
                }
              }
            }
          }
        }
        network_rule_collections = {
          allow_network = {
            name     = "allow-network"
            priority = 100
            action   = "Allow"
            rules = {
              ntp = {
                name              = "ntp"
                protocols         = ["UDP"]
                source_addresses  = ["10.10.0.0/16"]
                destination_fqdns = ["ntp.ubuntu.com"]
                destination_ports = ["123"]
              }
            }
          }
        }
      }
      ingress = {
        name     = "ingress"
        priority = 400
        nat_rule_collections = {
          publish = {
            name     = "publish"
            priority = 100
            rules = {
              web = {
                name                = "web"
                protocols           = ["TCP"]
                source_addresses    = ["203.0.113.0/24"]
                destination_address = "198.51.100.10"
                destination_ports   = ["443"]
                translated_address  = "10.10.1.10"
                translated_port     = 443
              }
            }
          }
        }
      }
    }
  }
}

diagnostic_settings = {
  fw_hub_logs = {
    name                 = "firewall-logs"
    log_analytics_ref    = "law_test"
    target_resource_type = "firewalls"
    target_resource_ref  = "fw_hub"
    logs = {
      application_rules = { category = "AzureFirewallApplicationRule" }
      network_rules     = { category = "AzureFirewallNetworkRule" }
    }
  }
}

# pre-requisites
public_ips = {
  pip_firewall = {
    name               = "pip-afw-dv-ne-01"
    resource_group_ref = "rg_test"
    sku                = "Standard"
    zones              = ["1", "2", "3"]
  }
}

virtual_networks = {
  vnet_hub = {
    name               = "vnet-hub-dv-ne-01"
    resource_group_ref = "rg_test"
    cidr               = ["10.0.0.0/16"]
    subnets = {
      snet_firewall = {
        name = "AzureFirewallSubnet"
        cidr = ["10.0.2.0/26"]
      }
    }
  }
}

log_analytics_workspaces = {
  law_test = {
    name               = "law-test-dv-ne-01"
    resource_group_ref = "rg_test"
    retention_in_days  = 30
  }
}

resource_groups = {
  rg_test = {
    name     = "rg-test-dv-ne-01"
    location = "northeurope"
  }
}
