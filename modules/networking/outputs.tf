output "public_ip_id" {
  description = "Resource ID of the Standard Public IP (used by Load Balancer)"
  value       = azurerm_public_ip.lb.id
}

output "public_ip_address" {
  description = "Allocated public IP address"
  value       = azurerm_public_ip.lb.ip_address
}

output "subnet_id" {
  description = "Resource ID of the VM subnet"
  value       = azurerm_subnet.vm.id
}

output "vnet_id" {
  description = "Resource ID of the Virtual Network"
  value       = azurerm_virtual_network.main.id
}
