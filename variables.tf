
variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Azure Resource Group Name"
  type        = string
}

variable "resource_group_location" {
  description = "Resource Group Location"
  type        = string
}

variable "location" {
  description = "Azure VM Location"
  type        = string
}

variable "vm_name" {
  description = "Azure Virtual Machine Name"
  type        = string
}

variable "ssh_key_name" {
  description = "Existing Azure SSH Public Key Name"
  type        = string
}

variable "ssh_key_resource_group" {
  description = "Resource Group containing SSH Public Key"
  type        = string
}
