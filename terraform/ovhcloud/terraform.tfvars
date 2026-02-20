# =============================================================================
# terraform/ovhcloud/terraform.tfvars — Configuración de OVHcloud
# =============================================================================
# NOTA: Este archivo está en .gitignore — NUNCA subir a git
# Contiene información sensible y debe permanecer local

# ── Credenciales (configuradas vía variables de entorno) ──────────────────
# Estas NO se definen aquí, sino en tu terminal antes de ejecutar terraform:
#
# export OVH_APPLICATION_KEY="tu-application-key-aqui"
# export OVH_APPLICATION_SECRET="tu-application-secret-aqui"
# export OVH_CONSUMER_KEY="tu-consumer-key-aqui"
#
# Además, descarga y ejecuta el openrc.sh de OVH:
#   source ~/openrc.sh
#   (Te pedirá la contraseña de tu cuenta OVH)
#
# Para obtener estas credenciales:
#   1. Ve a https://www.ovh.com/auth/api/login
#   2. Inicia sesión con tu cuenta OVH
#   3. Crea una nueva aplicación y guarda los datos

# ── Configuración de OpenStack ────────────────────────────────────────────

# Endpoint de la API de OVH
# Opciones: ovh-eu, ovh-ca, ovh-us
ovh_endpoint = "ovh-eu"

# Región de OVHcloud (OpenStack)
# Opciones comunes: GRA11, GRA7, BHS5, DE1, SYD1
region = "GRA11"

# ── Proyecto Public Cloud ─────────────────────────────────────────────────
# ID del proyecto Public Cloud de OVH
# Encuéntralo en OVH Control Panel > Public Cloud > Project ID
# o ejecuta: openstack project list
project_id = "cambiar-a-tu-project-id-aqui"

# ── Configuración de Instancia ────────────────────────────────────────────

# Flavor (tipo de instancia)
# b2-7 = 2 vCPU, 7GB RAM (recomendado para n8n)
# b2-15 = 4 vCPU, 15GB RAM (mejor rendimiento)
# b2-4 = 2 vCPU, 4GB RAM (alternativa económica)
flavor_name = "b2-7"

# Nombre de la imagen base
# Opciones: "Ubuntu 22.04", "Ubuntu 24.04", etc.
# Ejecuta para ver disponibles: openstack image list
image_name = "Ubuntu 22.04"

# ── Key Pair SSH ──────────────────────────────────────────────────────────
# IMPORTANTE: Este key pair DEBE existir en tu proyecto OVH
# Créalo en OVH Control Panel > Public Cloud > Key Pairs o con:
#   openstack keypair create my-keypair > my-keypair.pem
#   chmod 600 my-keypair.pem
keypair_name = "cambiar-a-tu-keypair-name-aqui"

# ── Headscale (VPN) ───────────────────────────────────────────────────────
# URL completa de tu servidor Headscale
# Ejemplo: https://headscale.tudominio.com o http://192.168.1.100:8080
headscale_url = "https://headscale.tudominio.com"

# Pre-auth key generada en Headscale
# Créala en tu servidor Headscale:
#   headscale preauthkeys create --user default --reusable --expiration 24h
# Ejemplo: 0123456789abcdef0123456789abcdef
headscale_auth_key = "tu-preauthkey-aqui-sensible"

# ── Metadatos (etiquetas para la instancia) ───────────────────────────────
tags = {
  project    = "n8n"
  managed_by = "terraform"
  environment = "production"  # Cambia a "staging" o "development" si es necesario
}
