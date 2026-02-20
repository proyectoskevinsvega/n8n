# =============================================================================
# terraform/azure/outputs.tf
# =============================================================================

output "vm_name" {
  description = "Nombre de la VM creada"
  value       = azurerm_linux_virtual_machine.n8n.name
}

output "vm_public_ip" {
  description = "IP pública de la VM (para SSH inicial)"
  value       = azurerm_public_ip.n8n.ip_address
}

output "vm_private_ip" {
  description = "IP privada en la VNet"
  value       = azurerm_network_interface.n8n.private_ip_address
}

output "tailscale_hostname" {
  description = "Hostname en Headscale"
  value       = "n8n-server-azure"
}

output "next_steps" {
  value = <<-EOT
    VM Azure creada. Próximos pasos:
    1. Esperar ~2 min para que cloud-init termine
    2. Verificar en Headscale: ssh user@VPS "tailscale status"
    3. Anotar la IP Headscale (100.64.x.x) del nodo
    4. Configurar GitHub Secret N8N_SERVER_IP con esa IP
    5. GitHub Actions desplegará n8n en cada push a main
  EOT
}
