# This is just as an example
vnet_subnet_id = "system"
env = "prod"
service_cidr = "10.0.4.0/24"
dns_service_ip = "10.0.4.10"
virtual_networks_subnets = {
    vnet_name     = "Ohad"
    address_space = ["10.0.0.0/16"]
    subnets = [
      {
        name    = "system"
        address = ["10.0.1.0/24"]
        nsg_rules = [{
          name                        = "system"
          priority                    = 100
          direction                   = "Outbound"
          access                      = "Allow"
          protocol                    = "Tcp"
          source_port_range           = "*"
          destination_port_range      = "*"
          source_address_prefix       = "*"
          destination_address_prefix  = "*"
          }]
      },
      {
        name    = "user"
        address = ["10.0.2.0/24"]
        nsg_rules = [{
          name                        = "user"
          priority                    = 100
          direction                   = "Outbound"
          access                      = "Allow"
          protocol                    = "Tcp"
          source_port_range           = "*"
          destination_port_range      = "*"
          source_address_prefix       = "*"
          destination_address_prefix  = "*"
          }]
      }
    ]
  }

aks_vm_size = "Standard_D2s_v3"
additional_nodes = [
  {
    name = "usernode"
    custom_labels = {}
    subnet_id = "user"
    vm_size = "Standard_D2s_v3"
    node_count = 1
  }
]