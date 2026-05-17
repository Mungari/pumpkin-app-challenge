locals {
  security_group_name   = "${azurerm_resource_group.network.name}-${lower(replace(azurerm_resource_group.network.location,"/\\s+/","-"))}-${var.env}-sg"
  virtual_network_name_prefix  = "${azurerm_resource_group.network.name}-${lower(replace(azurerm_resource_group.network.location,"/\\s+/","-"))}-${var.env}-vn"
}