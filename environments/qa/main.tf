module "resource_group" {
  source = "../../modules/azurerm_resource_group"

  resource_groups = var.resource_groups
}

module "virtual_network" {
  source     = "../../modules/azurerm_virtual_network"
  depends_on = [module.resource_group]

  virtual_networks = {
    for k, v in var.virtual_networks : k => merge(v, {
      resource_group_name = var.resource_groups[v.rg_key].name
    })
  }
}

module "subnet" {
  source     = "../../modules/azurerm_subnet"
  depends_on = [module.virtual_network]

  subnets = {
    for k, v in var.subnets : k => merge(v, {
      resource_group_name  = var.resource_groups[v.rg_key].name
      virtual_network_name = var.virtual_networks[v.vnet_key].name
    })
  }
}

module "linux_virtual_machine" {
  source     = "../../modules/azurerm_linux_virtual_machine"
  depends_on = [module.subnet]

  ssh_public_key = var.ssh_public_key
  admin_password = var.admin_password

  vms = {
    for k, v in var.vms : k => merge(v, {
      resource_group_name  = var.resource_groups[v.rg_key].name
      virtual_network_name = var.virtual_networks[var.subnets[v.subnet_key].vnet_key].name
      subnet_name          = var.subnets[v.subnet_key].name
    })
  }
}
