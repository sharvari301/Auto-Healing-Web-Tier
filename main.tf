locals {
  # Common tags applied to every resource — easy to filter in Azure Portal / Cost Management
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = "Platform-Team"
  }
}

# ─── Resource Group ────────────────────────────────────────────────────────────
resource "azurerm_resource_group" "main" {
  name     = "${var.project_name}-${var.environment}-rg"
  location = var.location
  tags     = local.common_tags
}

# ─── Networking Module ─────────────────────────────────────────────────────────
module "networking" {
  source = "./modules/networking"

  resource_group_name   = azurerm_resource_group.main.name
  location              = azurerm_resource_group.main.location
  project_name          = var.project_name
  environment           = var.environment
  vnet_address_space    = var.vnet_address_space
  subnet_address_prefix = var.subnet_address_prefix
  tags                  = local.common_tags
}

# ─── Load Balancer Module ──────────────────────────────────────────────────────
module "loadbalancer" {
  source = "./modules/loadbalancer"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  project_name        = var.project_name
  environment         = var.environment
  public_ip_id        = module.networking.public_ip_id
  tags                = local.common_tags
}

# ─── VM Scale Set Module ───────────────────────────────────────────────────────
module "vmss" {
  source = "./modules/vmss"

  resource_group_name     = azurerm_resource_group.main.name
  location                = azurerm_resource_group.main.location
  project_name            = var.project_name
  environment             = var.environment
  subnet_id               = module.networking.subnet_id
  backend_address_pool_id = module.loadbalancer.backend_address_pool_id
  health_probe_id         = module.loadbalancer.health_probe_id
  vm_sku                  = var.vm_sku
  instance_count          = var.instance_count
  admin_username          = var.admin_username
  admin_password          = var.admin_password
  use_docker              = var.use_docker
  docker_image            = var.docker_image
  tags                    = local.common_tags
}
