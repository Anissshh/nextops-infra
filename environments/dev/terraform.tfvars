environment = "dev"

resource_groups = {
  main = {
    name     = "rg-nextops-dev"
    location = "centralindia"
    tags = {
      environment = "dev"
      project     = "nextops"
      managed_by  = "terraform"
    }
  }
}

virtual_networks = {
  main = {
    name          = "vnet-nextops-dev"
    location      = "centralindia"
    rg_key        = "main"
    address_space = ["10.10.0.0/16"]
    tags = {
      environment = "dev"
      project     = "nextops"
      managed_by  = "terraform"
    }
  }
}

subnets = {
  frontend = {
    name             = "snet-nextops-dev"
    rg_key           = "main"
    vnet_key         = "main"
    address_prefixes = ["10.10.1.0/24"]
  }
}

vms = {}
