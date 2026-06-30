# ─── Standard Load Balancer ────────────────────────────────────────────────────
# Standard SKU supports health probes, availability zones, and VMSS integration
resource "azurerm_lb" "main" {
  name                = "${var.project_name}-${var.environment}-lb"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "PublicFrontend"
    public_ip_address_id = var.public_ip_id
  }
}

# ─── Backend Address Pool ──────────────────────────────────────────────────────
# VMSS instances register themselves here automatically
resource "azurerm_lb_backend_address_pool" "main" {
  loadbalancer_id = azurerm_lb.main.id
  name            = "${var.project_name}-${var.environment}-be-pool"
}

# ─── Health Probe ─────────────────────────────────────────────────────────[...]
# Checks / (NGINX root) every 15 s; removes VM from pool after 2 failures.
# The same probe ID is passed to VMSS automatic_instance_repair so Azure
# replaces the VM entirely after a configurable grace period.
resource "azurerm_lb_probe" "http" {
  loadbalancer_id     = azurerm_lb.main.id
  name                = "http-health-probe"
  protocol            = "Http"
  port                = 80
  request_path        = "/"
  interval_in_seconds = 15
  number_of_probes    = 2
}

# ─── Load Balancing Rule ────────────────────────────────────────────────────────[...]
resource "azurerm_lb_rule" "http" {
  loadbalancer_id                = azurerm_lb.main.id
  name                           = "http-rule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "PublicFrontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.main.id]
  probe_id                       = azurerm_lb_probe.http.id

  # Must be true when an outbound rule is defined on the same LB
  disable_outbound_snat = true
}

# ─── Outbound Rule ──────────────────────────────────────────────────────────[...]
# Gives VMSS VMs internet access for package downloads (apt, Docker pull)
resource "azurerm_lb_outbound_rule" "main" {
  name                    = "outbound-rule"
  loadbalancer_id         = azurerm_lb.main.id
  protocol                = "All"
  backend_address_pool_id = azurerm_lb_backend_address_pool.main.id
  allocated_outbound_ports = 1024

  frontend_ip_configuration {
    name = "PublicFrontend"
  }
}
