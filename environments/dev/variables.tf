variable "subscription_id" {
  description = "Azure Subscription ID. Leave null to use ARM_SUBSCRIPTION_ID environment variable."
  type        = string
  default     = null
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, qa, prod)."
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for Linux VM login (required when disable_password_authentication is true)."
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Admin password for Linux VM login (used only when disable_password_authentication is false). Set via TF_VAR_admin_password."
  type        = string
  default     = null
  sensitive   = true
}

variable "resource_groups" {
  description = "Map of Resource Groups to create."
  type = map(object({
    name     = string
    location = string
    tags     = optional(map(string), {})
  }))
}

variable "virtual_networks" {
  description = "Map of Virtual Networks to create."
  type = map(object({
    name          = string
    location      = string
    rg_key        = string
    address_space = list(string)
    dns_servers   = optional(list(string), [])
    tags          = optional(map(string), {})
  }))
}

variable "subnets" {
  description = "Map of Subnets to create."
  type = map(object({
    name              = string
    rg_key            = string
    vnet_key          = string
    address_prefixes  = list(string)
    service_endpoints = optional(list(string), [])
  }))
}

variable "vms" {
  description = "Map of Linux VMs to create."
  type = map(object({
    name                            = string
    location                        = string
    rg_key                          = string
    subnet_key                      = string
    size                            = string
    admin_username                  = string
    disable_password_authentication = optional(bool, true)
    ssh_public_key                  = optional(string)
    custom_data                     = optional(string)
    create_public_ip                = optional(bool, false)
    create_nsg                      = optional(bool, true)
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
