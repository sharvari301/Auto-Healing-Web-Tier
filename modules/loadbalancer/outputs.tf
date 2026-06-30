output "lb_id" {
  description = "Resource ID of the Load Balancer"
  value       = azurerm_lb.main.id
}

output "backend_address_pool_id" {
  description = "Resource ID of the backend address pool — referenced by VMSS network interface"
  value       = azurerm_lb_backend_address_pool.main.id
}

output "health_probe_id" {
  description = "Resource ID of the HTTP health probe — passed to VMSS automatic_instance_repair"
  value       = azurerm_lb_probe.http.id
}
