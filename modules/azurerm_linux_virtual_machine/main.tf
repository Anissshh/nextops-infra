data "azurerm_subnet" "this" {
  for_each = var.vms

  name                 = each.value.subnet_name
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = each.value.resource_group_name
}

resource "azurerm_public_ip" "this" {
  for_each = { for k, v in var.vms : k => v if v.create_public_ip }

  name                = coalesce(each.value.public_ip_name, "pip-${each.value.name}")
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = each.value.public_ip_allocation_method
  sku                 = each.value.public_ip_sku
  domain_name_label   = each.value.domain_name_label
  tags                = each.value.tags
}

resource "azurerm_network_security_group" "this" {
  for_each = { for k, v in var.vms : k => v if v.create_nsg }

  name                = coalesce(each.value.nsg_name, "nsg-${each.value.name}")
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tags                = each.value.tags

  dynamic "security_rule" {
    for_each = each.value.security_rules

    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
}

resource "azurerm_network_interface" "this" {
  for_each = var.vms

  name                = coalesce(each.value.nic_name, "nic-${each.value.name}")
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tags                = each.value.tags

  ip_configuration {
    name                          = each.value.ip_configuration_name
    subnet_id                     = data.azurerm_subnet.this[each.key].id
    private_ip_address_allocation = each.value.private_ip_address_allocation
    private_ip_address            = each.value.private_ip_address
    public_ip_address_id          = each.value.create_public_ip ? azurerm_public_ip.this[each.key].id : null
  }
}

resource "azurerm_network_interface_security_group_association" "this" {
  for_each = { for k, v in var.vms : k => v if v.create_nsg }

  network_interface_id      = azurerm_network_interface.this[each.key].id
  network_security_group_id = azurerm_network_security_group.this[each.key].id
}

resource "azurerm_linux_virtual_machine" "this" {
  for_each = var.vms

  name                            = each.value.name
  location                        = each.value.location
  resource_group_name             = each.value.resource_group_name
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  disable_password_authentication = each.value.disable_password_authentication
  admin_password                  = each.value.disable_password_authentication ? null : var.admin_password
  network_interface_ids           = [azurerm_network_interface.this[each.key].id]
  custom_data                     = each.value.custom_data != null ? base64encode(each.value.custom_data) : null
  tags                            = each.value.tags

  dynamic "admin_ssh_key" {
    for_each = each.value.disable_password_authentication ? [1] : []

    content {
      username   = each.value.admin_username
      public_key = coalesce(each.value.ssh_public_key, var.ssh_public_key)
    }
  }

  os_disk {
    name                 = each.value.os_disk.name
    caching              = each.value.os_disk.caching
    storage_account_type = each.value.os_disk.storage_account_type
    disk_size_gb         = each.value.os_disk.disk_size_gb
  }

  source_image_reference {
    publisher = each.value.source_image_reference.publisher
    offer     = each.value.source_image_reference.offer
    sku       = each.value.source_image_reference.sku
    version   = each.value.source_image_reference.version
  }

  dynamic "identity" {
    for_each = each.value.identity_type != null ? [1] : []

    content {
      type         = each.value.identity_type
      identity_ids = each.value.identity_ids
    }
  }
}
