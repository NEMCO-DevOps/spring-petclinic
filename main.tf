
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Azure Provider
provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}

# 1. Resource Group
resource "azurerm_resource_group" "demo" {
  name     = var.resource_group_name
  location = var.resource_group_location
}

# 2. Storage Account
resource "azurerm_storage_account" "storage" {
  name                     = "tfpracticestorage2026"
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    environment = "Terraform-Practice"
    project     = "Azure-Ansible"
  }
}

# 3. Existing SSH Public Key
data "azurerm_ssh_public_key" "existing" {
  name                = var.ssh_key_name
  resource_group_name = var.ssh_key_resource_group
}

# 4. Virtual Network
resource "azurerm_virtual_network" "vm_vnet" {
  name                = "ansible-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.demo.name
}

# 5. Subnet
resource "azurerm_subnet" "vm_subnet" {
  name                 = "ansible-subnet"
  resource_group_name  = azurerm_resource_group.demo.name
  virtual_network_name = azurerm_virtual_network.vm_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# 6. Public IP
resource "azurerm_public_ip" "vm_public_ip" {
  name                = "ansible-public-ip"
  location            = var.location
  resource_group_name = azurerm_resource_group.demo.name

  allocation_method = "Static"
  sku               = "Standard"
}

# 7. Network Security Group
resource "azurerm_network_security_group" "vm_nsg" {
  name                = "ansible-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.demo.name

  # Allow SSH from anywhere
  security_rule {
    name                       = "Allow-SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow Spring Petclinic from anywhere
  security_rule {
    name                       = "Allow-Spring-Petclinic"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8080"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 8. Network Interface
resource "azurerm_network_interface" "vm_nic" {
  name                = "ansible-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.demo.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_public_ip.id
  }
}

# 9. Associate NSG with NIC
resource "azurerm_network_interface_security_group_association" "nsg_association" {
  network_interface_id      = azurerm_network_interface.vm_nic.id
  network_security_group_id = azurerm_network_security_group.vm_nsg.id
}

# 10. Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "demo_vm" {
  name                = var.vm_name
  resource_group_name = azurerm_resource_group.demo.name
  location            = var.location

  size = "Standard_D4as_v5"

  admin_username                  = "azureuser"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.vm_nic.id
  ]

  # Existing Azure SSH Public Key
  admin_ssh_key {
    username   = "azureuser"
    public_key = data.azurerm_ssh_public_key.existing.public_key
  }

  # Ubuntu 22.04 LTS
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  # OS Disk
  os_disk {
    name                 = "ansible-controller-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 30
  }

  tags = {
    environment = "Terraform-Practice"
    project     = "Ansible-Controller"
    role        = "Ansible-Control-Node"
  }
}
