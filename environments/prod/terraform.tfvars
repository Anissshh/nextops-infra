environment = "prod"

resource_groups = {
  main = {
    name     = "rg-nextops-prod"
    location = "centralindia"
    tags = {
      environment = "prod"
      project     = "nextops"
      managed_by  = "terraform"
    }
  }
}

virtual_networks = {
  main = {
    name          = "vnet-nextops-prod"
    location      = "centralindia"
    rg_key        = "main"
    address_space = ["10.30.0.0/16"]
    tags = {
      environment = "prod"
      project     = "nextops"
      managed_by  = "terraform"
    }
  }
}

subnets = {
  frontend = {
    name             = "snet-nextops-prod"
    rg_key           = "main"
    vnet_key         = "main"
    address_prefixes = ["10.30.1.0/24"]
  }
}

vms = {}
