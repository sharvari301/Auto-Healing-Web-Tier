variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "project_name" {
  description = "Project name prefix"
  type        = string
}

variable "environment" {
  description = "Environment suffix"
  type        = string
}

variable "subnet_id" {
  description = "Resource ID of the VM subnet"
  type        = string
}

variable "backend_address_pool_id" {
  description = "Resource ID of the LB backend address pool"
  type        = string
}

variable "health_probe_id" {
  description = "Resource ID of the LB health probe — used to drive automatic_instance_repair"
  type        = string
}

variable "vm_sku" {
  description = "VM size (e.g. Standard_B1s)"
  type        = string
}

variable "instance_count" {
  description = "Number of VM instances"
  type        = number
}

variable "admin_username" {
  description = "Linux admin username"
  type        = string
}

variable "admin_password" {
  description = "Linux admin password (sensitive)"
  type        = string
  sensitive   = true
}

variable "use_docker" {
  description = "Whether to run NGINX via Docker"
  type        = bool
}

variable "docker_image" {
  description = "Docker image to pull and run (when use_docker = true)"
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
}
