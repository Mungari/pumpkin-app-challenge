variable "rg_group_name" {
  description = "your resource group name"
  type = string
  default = "test"
}

variable "rg_group_location" {
  description = "your resource group location"
  default = "West Europe"
  type = string
}

variable "virtual_network_cidr" {
  description = "virtual network CIDR"
  default = ["10.0.0.0/16"]
  type = list(string)
}

variable "dns_servers" {
  description = "dns_servers"
  default = ["10.0.0.4", "10.0.0.5"]
  type = list(string)
}

variable "env" {
  description = "your environment"
  type = string
  validation {
    condition = can(regex("^(prod|dev)$", var.env))
    error_message = "only dev or prod allowed"
  }
}

variable "virtual_networks_subnets" {
  type = object({
    vnet_name     = string
    address_space = list(string)
    subnets = list(object({
      name    = string
      address = list(string)
    }))
  })
}

variable "security_rules" {
  type = list(object({
    name                        = string
    priority                    = number
    direction                   = string
    access                      = string
    protocol                    = string
    source_port_range           = string
    destination_port_range      = string
    source_address_prefix       = string
    destination_address_prefix  = string
  }))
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

variable "service_cidr" {
  description = "The Network Range used by the Kubernetes service."
  type = string
}

variable "dns_service_ip" {
  description = "address used for kube-dns resolution"
  type = string
}