resource_groups = {
  qa = {
    name     = "rg-nextops-qa"
    location = "Central India"
  }
}

virtual_networks = {
  qa = {
    vnet_name     = "vnet-nextops-qa"
    vnet_location = "Central India"
    rg_name       = "rg-nextops-qa"
    address_space = ["10.20.0.0/16"]
  }
}

subnets = {
  qa = {
    subnet_name      = "snet-nextops-qa"
    rg_name          = "rg-nextops-qa"
    vnet_name        = "vnet-nextops-qa"
    address_prefixes = ["10.20.1.0/24"]
  }
}

linux_virtual_machines = {
  qa = {
    vm_name                   = "vm-nextops-qa"
    location                  = "Central India"
    rg_name                   = "rg-nextops-qa"
    vm_size                   = "Standard_B1s"
    admin_username            = "devopsadmin"
    admin_password            = "REPLACE_WITH_UNIQUE_QA_PASSWORD"
    subnet_name               = "snet-nextops-qa"
    vnet_name                 = "vnet-nextops-qa"
    ssh_source_address_prefix = "122.181.100.95/32"
  }
}
