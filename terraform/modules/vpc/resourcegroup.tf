resource "azurerm_resource_group" "network" {
  name     = "${var.rg_group_name}-network"
  location = var.location
}