output "resource_group_name" {
  description = "Name of the deployed resource group"
  value       = azurerm_resource_group.main.name
}

output "load_balancer_public_ip" {
  description = "Public IP of the Standard Load Balancer — paste this into a browser to test"
  value       = module.networking.public_ip_address
}

output "vmss_name" {
  description = "Name of the VM Scale Set"
  value       = module.vmss.vmss_name
}

output "web_url" {
  description = "Full HTTP URL of the auto-healing web tier"
  value       = "http://${module.networking.public_ip_address}"
}
