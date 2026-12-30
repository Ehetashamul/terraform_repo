resource_groups = {
  prod = {
    name     = "rg-nextops-prod"
    location = "Central India"
  }
}

virtual_networks = {
  prod = {
    vnet_name     = "vnet-nextops-prod"
    vnet_location = "Central India"
    rg_name       = "rg-nextops-prod"
    address_space = ["10.30.0.0/16"]
  }
}

subnets = {
  prod = {
    subnet_name      = "snet-nextops-prod"
    rg_name          = "rg-nextops-prod"
    vnet_name        = "vnet-nextops-prod"
    address_prefixes = ["10.30.1.0/24"]
  }
}

linux_virtual_machines = {
  prod = {
    vm_name                   = "vm-nextops-prod"
    location                  = "Central India"
    rg_name                   = "rg-nextops-prod"
    vm_size                   = "Standard_B1s"
    admin_username            = "devopsadmin"
    admin_password            = "REPLACE_WITH_UNIQUE_PROD_PASSWORD"
    subnet_name               = "snet-nextops-prod"
    vnet_name                 = "vnet-nextops-prod"
    ssh_source_address_prefix = "122.181.100.95/32"
  }
}
