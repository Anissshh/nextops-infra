environment = "qa"

resource_groups = {
  main = {
    name     = "rg-nextops-qa"
    location = "centralindia"
    tags = {
      environment = "qa"
      project     = "nextops"
      managed_by  = "terraform"
    }
  }
}

virtual_networks = {
  main = {
    name          = "vnet-nextops-qa"
    location      = "centralindia"
    rg_key        = "main"
    address_space = ["10.20.0.0/16"]
    tags = {
      environment = "qa"
      project     = "nextops"
      managed_by  = "terraform"
    }
  }
}

subnets = {
  frontend = {
    name             = "snet-nextops-qa"
    rg_key           = "main"
    vnet_key         = "main"
    address_prefixes = ["10.20.1.0/24"]
  }
}

vms = {}
