
# 1. Azure Subscription ID
variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
  default     = "2f4af406-dcd8-4b35-9a6f-cfa18591e1d3"
}

# 2. Resource Group
variable "resource_group_name" {
  description = "Azure Resource Group name"
  type        = string
  default     = "rg-terraform-grp"
}


variable "resource_group_location" {
  description = "Resource Group location"
  type        = string
  default     = "New Zealand North"
}

variable "location" {
  description = "VM and Networking location"
  type        = string
  default     = "New Zealand North"
}


# 4. Existing SSH Public Key
variable "ssh_key_name" {
  description = "Existing Azure SSH Public Key name"
  type        = string
  default     = "mujahed"
}

variable "ssh_key_resource_group" {
  description = "Resource Group containing SSH Public Key"
  type        = string
  default     = "NETWORKWATCHERRG"
}

# 5. VM Configuration
variable "vm_name" {
  description = "Azure Linux VM name"
  type        = string
  default     = "Ymn-Ansible-Ctrl"
}

# 6. SSH Access
variable "ssh_allowed_ip" {
  description = "Your public IP allowed to connect through SSH"
  type        = string
  default     = "103.174.26.57/32"
}
