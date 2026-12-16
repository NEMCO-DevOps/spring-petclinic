
variable "resource_group_name" {
  description = "Azure Resource Group name"
  type        = string
  default     = "RCG-CICD"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "Japan East"
}

variable "ssh_key_name" {
  description = "Existing Azure SSH public key name"
  type        = string
  default     = "mujahed-key"
}

variable "ssh_key_resource_group" {
  description = "Resource group containing SSH public key"
  type        = string
  default     = "NetworkWatcherRG"
}

variable "vnet_name" {
  type    = string
  default = "VNet-CICD"
}

variable "subnet_name" {
  type    = string
  default = "Subnet-CICD"
}

variable "nsg_name" {
  type    = string
  default = "NSG-CICD"
}

variable "public_ip_name" {
  type    = string
  default = "PublicIP-CICD"
}

variable "nic_name" {
  type    = string
  default = "NIC-CICD"
}

variable "vm_name" {
  type    = string
  default = "vm-CICD"
}

variable "vm_size" {
  type    = string
  default = "Standard_B2ats_v2"
}

variable "vm_user" {
  type    = string
  default = "azureuser"
}

variable "os_disk_name" {
  type    = string
  default = "OSDisk-CICD"
}

variable "ssh_source_address" {
  description = "Allowed SSH source IP/CIDR"
  type        = string
  default     = "0.0.0.0/0"
}

variable "app_source_address" {
  description = "Allowed application source IP/CIDR"
  type        = string
  default     = "0.0.0.0/0"
}
