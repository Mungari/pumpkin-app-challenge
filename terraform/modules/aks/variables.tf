variable "env" {
  description = "your environment"
  type = string
  validation {
    condition = can(regex("^(prod|dev)$", var.env))
    error_message = "only dev or prod allowed"
  }
}

variable "location" {
  description = "your resource group location"
  default = "West Europe"
  type = string
}

variable "rg_group_name" {
  description = "your resource group name"
  type = string
  default = "test"
}

variable "system_labels" {
  type = map(string)
  default = {}
}

variable "additional_nodes" {
  type = list(object({
    name                        = string
    subnet_id                   = string
    custom_labels               = map(string)
    vm_size                     = string
    node_count                  = number
  }))
  default = []
  description = "enable additional node pools"
}

variable "aks_node_count" {
  type = number
  default = 1
  description = "number of nodes in the default node pool"
}

variable "aks_vm_size" {
  type = string
  default = "Standard_D2_v2"
  description = "The size of the Virtual Machine"
}

variable "kubernetes_version" {
  default = "1.35"
  description = "Kubernetes version"
  type = string
}

variable "vnet_subnet_id" {
  description = "Subnet in which to deploy the nodepool. Must be a valid subnet name defined in the virtual_networks_subnets.subnets variable"
}

variable "subnet_ids" {
  description = "Map of subnet name to subnet ID from the VNet module"
  type        = map(string)
}

variable "service_cidr" {
  description = "The Network Range used by the Kubernetes service."
  type = string
}

variable "dns_service_ip" {
  description = "address used for kube-dns resolution"
  type = string
}