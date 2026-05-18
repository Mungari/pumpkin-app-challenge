locals {
  security_group_name   = "${azurerm_resource_group.network.name}-${lower(replace(azurerm_resource_group.network.location,"/\\s+/","-"))}-${var.env}-sg"
  virtual_network_name_prefix  = "${azurerm_resource_group.network.name}-${lower(replace(azurerm_resource_group.network.location,"/\\s+/","-"))}-${var.env}-vn"
  subnets_map = {
    for subnet in var.virtual_networks_subnets.subnets :
    subnet.name => subnet
  }

  # Flatten NSG rules into a map keyed by "subnet_name-rule_name"
  nsg_rules_flat = {
    for pair in flatten([
      for subnet in var.virtual_networks_subnets.subnets : [
        for rule in subnet.nsg_rules : {
          key         = "${subnet.name}-${rule.name}"
          subnet_name = subnet.name
          rule        = rule
        }
      ]
    ]) : pair.key => pair
  }
}