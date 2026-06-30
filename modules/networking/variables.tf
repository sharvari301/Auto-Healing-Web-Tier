variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "project_name" {
  description = "Project name prefix for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment suffix for resource naming"
  type        = string
}

variable "vnet_address_space" {
  description = "VNet CIDR blocks"
  type        = list(string)
}

variable "subnet_address_prefix" {
  description = "VM subnet CIDR prefix"
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
}
