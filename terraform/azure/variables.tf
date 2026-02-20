# =============================================================================
# terraform/azure/variables.tf
# =============================================================================

variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "East US"
}

variable "resource_group_name" {
  description = "Nombre del resource group"
  type        = string
  default     = "rg-n8n"
}

variable "vm_size" {
  description = "Tamaño de la VM (Standard_B2s = 2 vCPU, 4 GB RAM)"
  type        = string
  default     = "Standard_B2s"
}

variable "os_disk_size_gb" {
  description = "Disco del SO en GB"
  type        = number
  default     = 50
}

variable "admin_username" {
  description = "Usuario SSH"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Clave pública SSH para acceder a la VM"
  type        = string
  sensitive   = true
}

variable "headscale_url" {
  description = "URL de tu servidor Headscale"
  type        = string
}

variable "headscale_auth_key" {
  description = "Pre-auth key de Headscale"
  type        = string
  sensitive   = true
}

variable "allowed_ssh_cidr" {
  description = "CIDR desde el que se permite SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "tags" {
  description = "Tags aplicados a todos los recursos"
  type        = map(string)
  default = {
    project    = "n8n"
    managed_by = "terraform"
  }
}
