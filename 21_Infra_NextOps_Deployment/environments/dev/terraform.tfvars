resource_groups = {
  dev = {
    name     = "rg-nextops-dev"
    location = "Central India"
  }
}

virtual_networks = {
  dev = {
    vnet_name     = "vnet-nextops-dev"
    vnet_location = "Central India"
    rg_name       = "rg-nextops-dev"
    address_space = ["10.10.0.0/16"]
  }
}

subnets = {
  dev = {
    subnet_name      = "snet-nextops-dev"
    rg_name          = "rg-nextops-dev"
    vnet_name        = "vnet-nextops-dev"
    address_prefixes = ["10.10.1.0/24"]
  }
}

linux_virtual_machines = {
  dev = {
    vm_name                   = "vm-nextops-dev"
    location                  = "Central India"
    rg_name                   = "rg-nextops-dev"
    vm_size                   = "Standard_B1s"
    admin_username            = "devopsadmin"
    admin_password            = "P@ssw01rd@123"
    subnet_name               = "snet-nextops-dev"
    vnet_name                 = "vnet-nextops-dev"
    ssh_source_address_prefix = "122.181.100.95/32"
  }
}