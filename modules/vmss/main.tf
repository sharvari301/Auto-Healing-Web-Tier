locals {
  # Choose cloud-init script based on use_docker flag
  # templatefile() renders the YAML with variable substitution at plan time
  custom_data = var.use_docker ? base64encode(
    templatefile("${path.root}/scripts/cloud-init-docker.yaml", {
      docker_image = var.docker_image
    })
    ) : base64encode(
    file("${path.root}/scripts/cloud-init-nginx.yaml")
  )
}

# ─── Linux VM Scale Set ────────────────────────────────────────────────────────
resource "azurerm_linux_virtual_machine_scale_set" "main" {
  name                = "${var.project_name}-${var.environment}-vmss"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.vm_sku
  instances           = var.instance_count
  admin_username      = var.admin_username
  admin_password      = var.admin_password

  # Password auth enabled for simplicity; use SSH keys + disable_password_authentication = true in production
  disable_password_authentication = false

  # Rolling: upgrades are applied in batches → zero downtime OS/extension updates
  upgrade_mode = "Rolling"

  # health_probe_id wires the LB health probe into the VMSS health model.
  # When the probe marks a VM unhealthy, automatic_instance_repair replaces it.
  health_probe_id = var.health_probe_id

  # cloud-init runs on first boot: installs NGINX (or Docker + image pull)
  custom_data = local.custom_data

  tags = var.tags

  # ── OS Image ────────────────────────────────────────────────────────────────
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  # ── Network Interface ───────────────────────────────────────────────────────
  network_interface {
    name    = "vmss-nic"
    primary = true

    ip_configuration {
      name      = "vmss-ip-config"
      primary   = true
      subnet_id = var.subnet_id

      # Registers each VM instance into the LB backend pool automatically
      load_balancer_backend_address_pool_ids = [var.backend_address_pool_id]
    }
  }

  # ── Auto-Healing ────────────────────────────────────────────────────────────
  # Azure monitors health via the LB probe (health_probe_id above).
  # After grace_period (30 min), an unhealthy VM is automatically deleted
  # and replaced with a fresh instance — self-healing without manual action.
  automatic_instance_repair {
    enabled      = true
    grace_period = "PT30M"  # ISO 8601 duration: 30 minutes warm-up before repair starts
  }

  # ── Rolling Upgrade Policy ──────────────────────────────────────────────────
  # Upgrades at most 50 % of instances at once; keeps the other 50 % serving.
  rolling_upgrade_policy {
    max_batch_instance_percent              = 50
    max_unhealthy_instance_percent          = 50
    max_unhealthy_upgraded_instance_percent = 50
    pause_time_between_batches              = "PT0S"
  }
}
