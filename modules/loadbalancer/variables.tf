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

variable "public_ip_id" {
  description = "Resource ID of the public IP to attach to the Load Balancer frontend"
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
}
