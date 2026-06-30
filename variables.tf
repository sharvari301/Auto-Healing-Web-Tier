variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "project_name" {
  description = "Short name used as prefix for all Azure resource names"
  type        = string
  default     = "autoheal"
}

variable "environment" {
  description = "Environment tag (dev / staging / prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region where all resources are deployed"
  type        = string
  default     = "australiaeast"
}

variable "vnet_address_space" {
  description = "CIDR block for the Virtual Network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefix" {
  description = "CIDR prefix for the VM subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "vm_sku" {
  description = "VM size for each VMSS instance (B1s = 1 vCPU / 1 GB RAM)"
  type        = string
  default     = "Standard_B1s"
}

variable "instance_count" {
  description = "Number of VM instances in the scale set (minimum 2 for N+1)"
  type        = number
  default     = 2

  validation {
    condition     = var.instance_count >= 2
    error_message = "instance_count must be >= 2 to satisfy the N+1 availability requirement."
  }
}

variable "admin_username" {
  description = "Linux admin username for VMSS instances"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Linux admin password — use TF_VAR_admin_password env var; never commit plain text"
  type        = string
  sensitive   = true
}

variable "use_docker" {
  description = "Set to true to run NGINX inside a Docker container instead of native install (bonus)"
  type        = bool
  default     = false
}

variable "docker_image" {
  description = "Docker image URI (used only when use_docker = true)"
  type        = string
  default     = "ghcr.io/YOUR_GITHUB_USERNAME/nginx-welcome:latest"
}
