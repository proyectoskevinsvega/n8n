# =============================================================================
# terraform/aws/terraform.tfvars — Configuración de AWS
# =============================================================================
# NOTA: Este archivo está en .gitignore — NUNCA subir a git
# Contiene información sensible y debe permanecer local

# ── Credenciales (configuradas vía variables de entorno) ──────────────────
# Estas NO se definen aquí, sino en tu terminal antes de ejecutar terraform:
#
# export AWS_ACCESS_KEY_ID="tu-access-key-id-aqui"
# export AWS_SECRET_ACCESS_KEY="tu-secret-access-key-aqui"
#
# Obtén estas credenciales en AWS Console > IAM > Users > Security Credentials

# ── Configuración de Instancia ────────────────────────────────────────────

# Región de AWS donde se creará la instancia
# Opciones comunes: us-east-1, us-west-2, eu-west-1
region = "us-east-1"

# Tipo de instancia EC2
# t3.small = 2 vCPU, 2GB RAM (recomendado para n8n)
# t3.micro = 1 vCPU, 1GB RAM (muy limitado)
# t3.medium = 2 vCPU, 4GB RAM (mejor rendimiento)
instance_type = "t3.small"

# Tamaño del volumen raíz en GB
# Mínimo recomendado: 50GB para n8n + Docker
root_volume_size_gb = 50

# ── Key Pair SSH ──────────────────────────────────────────────────────────
# IMPORTANTE: Este key pair DEBE existir en tu cuenta AWS
# Crearla en AWS Console > EC2 > Key Pairs o con:
#   aws ec2 create-key-pair --key-name tu-key-name --region us-east-1
key_name = "cambiar-a-tu-key-pair-aqui"

# ── Headscale (VPN) ───────────────────────────────────────────────────────
# URL completa de tu servidor Headscale
# Ejemplo: https://headscale.tudominio.com o http://192.168.1.100:8080
headscale_url = "https://headscale.tudominio.com"

# Pre-auth key generada en Headscale
# Créala en tu servidor Headscale:
#   headscale preauthkeys create --user default --reusable --expiration 24h
# Ejemplo de salida: 0123456789abcdef0123456789abcdef
headscale_auth_key = "tu-preauthkey-aqui-sensible"

# ── Firewall (SSH) ────────────────────────────────────────────────────────
# CIDR permitidos para SSH (no recomendado 0.0.0.0/0 en producción)
# Ejemplos:
#   - ["203.0.113.45/32"]                    (tu IP específica)
#   - ["203.0.113.0/24"]                     (tu rango de red)
#   - ["0.0.0.0/0"]                          (cualquiera — INSEGURO)
allowed_ssh_cidr = ["0.0.0.0/0"]

# ── Tags (etiquetas para organizar recursos) ──────────────────────────────
tags = {
  project    = "n8n"
  managed_by = "terraform"
  environment = "production"  # Cambia a "staging" o "development" si es necesario
}
