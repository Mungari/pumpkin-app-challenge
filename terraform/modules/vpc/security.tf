resource "azurerm_network_security_group" "aks" {
  for_each = local.subnets_map

  name                = "nsg-${each.key}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags = {
    environment = var.env
  }
}

# Apply each rule to the correct NSG
resource "azurerm_network_security_rule" "rules" {
  for_each = local.nsg_rules_flat

  name                        = each.value.rule.name
  priority                    = each.value.rule.priority
  direction                   = each.value.rule.direction
  access                      = each.value.rule.access
  protocol                    = each.value.rule.protocol
  source_port_range           = each.value.rule.source_port_range
  destination_port_range      = each.value.rule.destination_port_range
  source_address_prefix       = each.value.rule.source_address_prefix
  destination_address_prefix  = each.value.rule.destination_address_prefix
  resource_group_name         = azurerm_resource_group.network.name 
  network_security_group_name = azurerm_network_security_group.aks[each.value.subnet_name].name
}

# Associate each NSG to its subnet
resource "azurerm_subnet_network_security_group_association" "assoc" {
  for_each = local.subnets_map
  subnet_id                 = azurerm_subnet.aks[each.key].id
  network_security_group_id = azurerm_network_security_group.aks[each.key].id
}