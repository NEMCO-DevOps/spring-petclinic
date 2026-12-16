
output "vm_name" {
  description = "Azure VM name"
  value       = azurerm_linux_virtual_machine.demo_vm.name
}

output "public_ip" {
  description = "VM Public IP address"
  value       = azurerm_public_ip.vm_public_ip.ip_address
}

output "private_ip" {
  description = "VM Private IP address"
  value       = azurerm_network_interface.vm_nic.private_ip_address
}

output "application_url" {
  description = "Spring Petclinic application URL"
  value       = "http://${azurerm_public_ip.vm_public_ip.ip_address}:8080"
}

output "ssh_command" {
  description = "SSH connection command"
  value       = "ssh azureuser@${azurerm_public_ip.vm_public_ip.ip_address}"
}
