
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Resource Group
resource "azurerm_resource_group" "cicd_rg" {
  name     = var.resource_group_name
  location = var.location
}

# Existing Azure SSH Public Key
data "azurerm_ssh_public_key" "existing_key" {
  name                = var.ssh_key_name
  resource_group_name = var.ssh_key_resource_group
}

# Virtual Network
resource "azurerm_virtual_network" "cicd_vnet" {
  name                = var.vnet_name
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.cicd_rg.location
  resource_group_name = azurerm_resource_group.cicd_rg.name
}

# Subnet
resource "azurerm_subnet" "cicd_subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.cicd_rg.name
  virtual_network_name = azurerm_virtual_network.cicd_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Network Security Group
resource "azurerm_network_security_group" "cicd_nsg" {
  name                = var.nsg_name
  location            = azurerm_resource_group.cicd_rg.location
  resource_group_name = azurerm_resource_group.cicd_rg.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_address
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-SpringBoot-8080"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8080"
    source_address_prefix      = var.app_source_address
    destination_address_prefix = "*"
  }
}

# Public IP
resource "azurerm_public_ip" "cicd_public_ip" {
  name                = var.public_ip_name
  location            = azurerm_resource_group.cicd_rg.location
  resource_group_name = azurerm_resource_group.cicd_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# Network Interface
resource "azurerm_network_interface" "cicd_nic" {
  name                = var.nic_name
  location            = azurerm_resource_group.cicd_rg.location
  resource_group_name = azurerm_resource_group.cicd_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.cicd_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.cicd_public_ip.id
  }
}

# Attach NSG to NIC
resource "azurerm_network_interface_security_group_association" "cicd_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.cicd_nic.id
  network_security_group_id = azurerm_network_security_group.cicd_nsg.id
}

# Ubuntu Virtual Machine
resource "azurerm_linux_virtual_machine" "cicd_vm" {
  name                = var.vm_name
  computer_name       = var.vm_name
  resource_group_name = azurerm_resource_group.cicd_rg.name
  location            = azurerm_resource_group.cicd_rg.location

  size           = var.vm_size
  admin_username = var.vm_user

  network_interface_ids = [
    azurerm_network_interface.cicd_nic.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.vm_user
    public_key = data.azurerm_ssh_public_key.existing_key.public_key
  }

  os_disk {
    name                 = var.os_disk_name
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  boot_diagnostics {}
}
