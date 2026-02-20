#!/bin/bash
# =============================================================================
# cloud-init.sh — Inicialización del servidor n8n
#
# Reutilizado por Terraform (Azure, AWS, OVHcloud) como user_data / cloud-init.
# Variables interpoladas por Terraform:
#   ${headscale_url}      — URL de tu servidor Headscale
#   ${headscale_auth_key} — Pre-auth key generada en Headscale
#   ${node_name}          — Nombre del nodo (ej: n8n-server-azure)
# =============================================================================

set -euo pipefail
exec > /var/log/cloud-init-n8n.log 2>&1

export DEBIAN_FRONTEND=noninteractive

echo "=== [1/6] Actualizando paquetes ==="
apt-get update -qq
apt-get upgrade -y -qq
apt-get install -y -qq \
  curl wget git htop vim \
  ca-certificates gnupg lsb-release \
  chrony ufw fail2ban netcat-openbsd

echo "=== [2/6] Instalando Docker ==="
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" > /etc/apt/sources.list.d/docker.list

apt-get update -qq
apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-compose-plugin
systemctl enable docker
systemctl start docker
usermod -aG docker ubuntu

echo "=== [3/6] Instalando Tailscale ==="
curl -fsSL https://tailscale.com/install.sh | sh

echo "=== [4/6] Conectando a Headscale ==="
tailscale up \
  --login-server "${headscale_url}" \
  --authkey "${headscale_auth_key}" \
  --hostname "${node_name}" \
  --accept-routes \
  --accept-dns=false

echo "=== [5/6] Configurando firewall (UFW) ==="
ufw --force enable
ufw allow in on tailscale0   # todo el tráfico de Tailscale permitido
ufw allow 22/tcp             # SSH (restringir a IP de admin en producción)
ufw allow 41641/udp          # WireGuard (Tailscale)
ufw deny 5678/tcp            # n8n — solo accesible via Tailscale o proxy
ufw reload

echo "=== [6/6] Servicios de sistema ==="
systemctl enable fail2ban chrony
systemctl start fail2ban chrony

echo "=== Cloud-init n8n completado ==="
echo "IP Tailscale: $(tailscale ip -4 2>/dev/null || echo 'pendiente')"
