# Optional override for a separate VM exercise. Supply TF_VAR_ssh_public_key.
vms = {
  web = {
    name             = "vm-nextops-dev"
    location         = "centralindia"
    rg_key           = "main"
    subnet_key       = "frontend"
    size             = "Standard_B1ms"
    admin_username   = "azureuser"
    create_public_ip = false
    create_nsg       = true
    security_rules   = []
    tags = {
      environment = "dev"
      project     = "nextops"
      managed_by  = "terraform"
    }
  }
}
