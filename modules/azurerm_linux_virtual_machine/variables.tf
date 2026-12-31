variable "vms" {
  description = "Map of Azure Linux Virtual Machines (with optional Public IP, NSG, and NIC) to create."
  type = map(object({
    name                            = string
    location                        = string
    resource_group_name             = string
    virtual_network_name            = string
    subnet_name                     = string
    size                            = string
    admin_username                  = string
    disable_password_authentication = optional(bool, true)
    ssh_public_key                  = optional(string)
    custom_data                     = optional(string)
    nic_name                        = optional(string)
    ip_configuration_name           = optional(string, "internal")
    private_ip_address_allocation   = optional(string, "Dynamic")
    private_ip_address              = optional(string)
    create_public_ip                = optional(bool, false)
    public_ip_name                  = optional(string)
    public_ip_allocation_method     = optional(string, "Static")
    public_ip_sku                   = optional(string, "Standard")
    domain_name_label               = optional(string)
    create_nsg                      = optional(bool, true)
    nsg_name                        = optional(string)
    identity_type                   = optional(string)
    identity_ids                    = optional(list(string))
    tags                            = optional(map(string), {})

    security_rules = optional(list(object({
      name                       = string
      priority                   = number
      direction                  = optional(string, "Inbound")
      access                     = optional(string, "Allow")
      protocol                   = optional(string, "Tcp")
      source_port_range          = optional(string, "*")
      destination_port_range     = string
      source_address_prefix      = optional(string, "*")
      destination_address_prefix = optional(string, "*")
    })), [])

    os_disk = optional(object({
      name                 = optional(string)
      caching              = optional(string, "ReadWrite")
      storage_account_type = optional(string, "Standard_LRS")
      disk_size_gb         = optional(number)
    }), {})

    source_image_reference = optional(object({
      publisher = string
      offer     = string
      sku       = string
      version   = optional(string, "latest")
      }), {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts"
      version   = "latest"
    })
  }))
}

variable "ssh_public_key" {
  description = "Default SSH public key applied to VMs when disable_password_authentication is true and per-VM ssh_public_key is omitted."
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Admin password used only when disable_password_authentication is false. Pass via TF_VAR_admin_password or -var."
  type        = string
  default     = null
  sensitive   = true
}
