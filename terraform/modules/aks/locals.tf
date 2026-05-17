locals {
  aks_name   = "${azurerm_resource_group.aks.name}-${lower(replace(azurerm_resource_group.aks.location,"/\\s+/","-"))}-${var.env}"
}