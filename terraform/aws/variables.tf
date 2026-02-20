# =============================================================================
# terraform/aws/variables.tf
# =============================================================================

variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Tipo de instancia EC2 (t3.small = 2 vCPU, 2 GB)"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size_gb" {
  description = "Disco raíz en GB"
  type        = number
  default     = 50
}

variable "key_name" {
  description = "Nombre del key pair EC2 para SSH"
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

variable "allowed_ssh_cidr" {
  description = "CIDR desde el que se permite SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "tags" {
  description = "Tags aplicados a los recursos"
  type        = map(string)
  default = {
    project    = "n8n"
    managed_by = "terraform"
  }
}
