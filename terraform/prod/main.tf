module "vpc" {
  source = "../modules/vpc"
  env   = var.env
  security_rules = var.security_rules
  virtual_networks_subnets = var.virtual_networks_subnets
}

module "aks" {
  source = "../modules/aks"
  env = var.env
  system_labels = var.system_labels
  vnet_subnet_id = module.vpc.subnet_ids[var.vnet_subnet_id]
  additional_nodes = var.additional_nodes
  aks_node_count = var.aks_node_count
  aks_vm_size = var.aks_vm_size
  kubernetes_version = var.kubernetes_version
  subnet_ids = module.vpc.subnet_ids
  dns_service_ip = var.dns_service_ip
  service_cidr = var.service_cidr
}