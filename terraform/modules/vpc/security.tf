resource "azurerm_network_security_group" "aks" {
  depends_on          = [ azurerm_resource_group.network ]
  name                = local.security_group_name
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags = {
    environment = var.env
  }
}


resource "azurerm_network_security_rule" "aks" {
  depends_on = [ azurerm_network_security_group.aks ]
  count                       = length(var.security_rules)
  name                        = var.security_rules[count.index].name
  priority                    = var.security_rules[count.index].priority
  direction                   = var.security_rules[count.index].direction
  access                      = var.security_rules[count.index].access
  protocol                    = var.security_rules[count.index].protocol
  source_port_range           = var.security_rules[count.index].source_port_range
  destination_port_range      = var.security_rules[count.index].destination_port_range
  source_address_prefix       = var.security_rules[count.index].source_address_prefix
  destination_address_prefix  = var.security_rules[count.index].destination_address_prefix
  resource_group_name         = azurerm_resource_group.network.name
  network_security_group_name = azurerm_network_security_group.aks.name
}