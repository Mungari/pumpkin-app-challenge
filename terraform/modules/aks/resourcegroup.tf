resource "azurerm_resource_group" "aks" {
  name     = "${var.rg_group_name}-k8s"
  location = var.location
}