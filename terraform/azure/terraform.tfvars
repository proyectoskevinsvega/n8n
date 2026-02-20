# =============================================================================
# terraform/azure/terraform.tfvars — Configuración de Azure
# =============================================================================
# NOTA: Este archivo está en .gitignore — NUNCA subir a git
# Contiene información sensible y debe permanecer local

# ── Credenciales (configuradas vía variables de entorno) ──────────────────
# Estas NO se definen aquí, sino en tu terminal antes de ejecutar terraform:
#
# export ARM_CLIENT_ID="tu-client-id-aqui"
# export ARM_CLIENT_SECRET="tu-client-secret-aqui"
# export ARM_TENANT_ID="tu-tenant-id-aqui"
# export ARM_SUBSCRIPTION_ID="tu-subscription-id-aqui"
#
# Para obtener estas credenciales:
#   1. Ve a Azure Portal > Azure Active Directory > App registrations
#   2. Crea una aplicación o usa una existente
#   3. En Certificates & secrets, crea un nuevo client secret
#   4. En Overview, obtén el Application ID y Directory ID

# ── Configuración de Ubicación y Recursos ─────────────────────────────────

# Región/Ubicación de Azure
# Opciones comunes: East US, West US, North Europe, UK South
location = "East US"

# Nombre del Resource Group (contenedor de recursos Azure)
# Se creará automáticamente si no existe
resource_group_name = "rg-n8n"

# ── Configuración de VM ───────────────────────────────────────────────────

# Tamaño de la VM
# Standard_B2s = 2 vCPU, 4GB RAM (recomendado para n8n)
# Standard_B1s = 1 vCPU, 1GB RAM (muy limitado)
# Standard_B2ms = 2 vCPU, 8GB RAM (mejor rendimiento)
vm_size = "Standard_B2s"

# Tamaño del disco del SO en GB
# Mínimo recomendado: 50GB para n8n + Docker
os_disk_size_gb = 50

# Usuario administrativo SSH
admin_username = "ubuntu"

# ── Clave SSH Pública ─────────────────────────────────────────────────────
# IMPORTANTE: Debes proporcionar tu clave pública SSH
# Genera una clave SSH si no tienes:
#   ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
# Luego obtén la clave pública:
#   cat ~/.ssh/id_rsa.pub
# Ejemplo de salida: ssh-rsa AAAA... user@host
ssh_public_key = "ssh-rsa AAAA... cambiar-a-tu-clave-publica-aqui"

# ── Headscale (VPN) ───────────────────────────────────────────────────────
# URL completa de tu servidor Headscale
# Ejemplo: https://headscale.tudominio.com o http://192.168.1.100:8080
headscale_url = "https://headscale.tudominio.com"

# Pre-auth key generada en Headscale
# Créala en tu servidor Headscale:
#   headscale preauthkeys create --user default --reusable --expiration 24h
# Ejemplo: 0123456789abcdef0123456789abcdef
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
