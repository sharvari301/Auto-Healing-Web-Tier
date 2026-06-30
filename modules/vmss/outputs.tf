output "vmss_name" {
  description = "Name of the VM Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.main.name
}

output "vmss_id" {
  description = "Resource ID of the VM Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.main.id
}
