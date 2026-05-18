resource "azurerm_kubernetes_cluster" "aks" {
  name                = local.aks_name
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  dns_prefix          = azurerm_resource_group.aks.name
  kubernetes_version = var.kubernetes_version

  default_node_pool {
    name       = "system"
    node_count = var.aks_node_count
    vm_size    = var.aks_vm_size
    auto_scaling_enabled = false
    node_labels = var.system_labels
    vnet_subnet_id = var.vnet_subnet_id
  }

  identity {
    type = "SystemAssigned"
  }
# Source - https://stackoverflow.com/a/68105889
# Posted by Richard Wolford, modified by community. See post 'Timeline' for change history
# Retrieved 2026-05-17, License - CC BY-SA 4.0

network_profile {
    network_plugin = "azure"
    network_policy = "azure"
    service_cidr = var.service_cidr
    dns_service_ip = var.dns_service_ip
  }

  tags = {
    environment = var.env
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "user" {
  for_each = { for pool in var.additional_nodes : pool.name => pool }

  name                  = each.value.name
  node_count            = each.value.node_count
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  vm_size               = each.value.vm_size
  vnet_subnet_id        = var.subnet_ids[each.value.subnet_id]

  node_labels = each.value.custom_labels
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate
  sensitive = true
}

output "kube_config" {
  value = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive = true
}