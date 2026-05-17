resource "azurerm_virtual_network" "aks" {
  name                = "${local.virtual_network_name_prefix}-${var.virtual_networks_subnets.vnet_name}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = var.virtual_networks_subnets.address_space
  dns_servers         = var.dns_servers

  tags = {
    environment = var.env
  }
}

resource "azurerm_subnet" "aks" {
  for_each = {
    for subnet in var.virtual_networks_subnets.subnets :
    subnet.name => subnet
  }

  name                 = each.value.name
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.aks.name
  address_prefixes     = each.value.address
}