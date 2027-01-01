terraform {
  backend "azurerm" {
    resource_group_name  = "forbackend"
    storage_account_name = "akbackendstorage"
    container_name       = "backend"
    key                  = "nextops/dev.terraform.tfstate"

    use_azuread_auth = true
  }
}