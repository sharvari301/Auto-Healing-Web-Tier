# ─── Public IP ─────────────────────────────────────────────────────────────────
# Standard SKU required by Standard Load Balancer
resource "azurerm_public_ip" "lb" {
  name                = "${var.project_name}-${var.environment}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# ─── Virtual Network ───────────────────────────────────────────────────────────
resource "azurerm_virtual_network" "main" {
  name                = "${var.project_name}-${var.environment}-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# ─── VM Subnet ─────────────────────────────────────────────────────────────────
resource "azurerm_subnet" "vm" {
  name                 = "${var.project_name}-${var.environment}-vm-snet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.subnet_address_prefix]
}

# ─── Network Security Group ────────────────────────────────────────────────────
resource "azurerm_network_security_group" "vm" {
  name                = "${var.project_name}-${var.environment}-vm-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  # Allow HTTP traffic from the internet (Load Balancer forwards to this port)
  security_rule {
    name                       = "AllowHTTPInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # SSH — restrict source to your IP in production; left open here for demo
  security_rule {
    name                       = "AllowSSHInbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"   # 🔒 Change to your IP in production
    destination_address_prefix = "*"
  }
}

# ─── Associate NSG → Subnet ────────────────────────────────────────────────────
resource "azurerm_subnet_network_security_group_association" "vm" {
  subnet_id                 = azurerm_subnet.vm.id
  network_security_group_id = azurerm_network_security_group.vm.id
}
