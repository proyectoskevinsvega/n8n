# =============================================================================
# terraform/ovhcloud/variables.tf
# =============================================================================

variable "ovh_endpoint" {
  description = "Endpoint de la API de OVH (ovh-eu, ovh-ca, ovh-us)"
  type        = string
  default     = "ovh-eu"
}

variable "region" {
  description = "Región de OVHcloud"
  type        = string
  default     = "GRA11"
}

variable "project_id" {
  description = "ID del proyecto Public Cloud de OVH"
  type        = string
}

variable "flavor_name" {
  description = "Tipo de instancia OVH (b2-7 = 2 vCPU, 7 GB)"
  type        = string
  default     = "b2-7"
}

variable "image_name" {
  description = "Nombre de la imagen base"
  type        = string
  default     = "Ubuntu 22.04"
}

variable "keypair_name" {
  description = "Nombre del keypair SSH en el proyecto OVH"
  type        = string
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

variable "tags" {
  description = "Metadatos aplicados a la instancia"
  type        = map(string)
  default = {
    project    = "n8n"
    managed_by = "terraform"
  }
}
