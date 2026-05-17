output "subnet_ids" {
  description = "Map of subnet name to subnet ID"
  value = {
    for name, subnet in azurerm_subnet.aks :
    name => subnet.id
  }
}