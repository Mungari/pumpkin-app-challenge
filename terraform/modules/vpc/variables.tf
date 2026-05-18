variable "rg_group_name" {
  description = "your resource group name"
  type = string
  default = "test"
}

variable "location" {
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
  default = []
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
      nsg_rules = list(map(string))
    }))
  })
}

# variable "security_rules" {
#   type = list(object({
#     name                        = string
#     priority                    = number
#     direction                   = string
#     access                      = string
#     protocol                    = string
#     source_port_range           = string
#     destination_port_range      = string
#     source_address_prefix       = string
#     destination_address_prefix  = string
#   }))
# }