output "public_ip_address" {
  description = "CareerFlow Azure VM public IP"
  value       = azurerm_public_ip.careerflow.ip_address
}

output "ssh_command" {
  description = "Command to connect to the Ubuntu server"
  value       = "ssh -i ~/.ssh/careerflow_azure ${var.admin_username}@${azurerm_public_ip.careerflow.ip_address}"
}

output "resource_group_name" {
  value = azurerm_resource_group.careerflow.name
}

output "virtual_machine_name" {
  value = azurerm_linux_virtual_machine.careerflow.name
}
