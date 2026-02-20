# =============================================================================
# terraform/ovhcloud/outputs.tf
# =============================================================================

output "instance_name" {
  value = openstack_compute_instance_v2.n8n.name
}

output "public_ip" {
  description = "IP pública asignada por OVH (Ext-Net)"
  value = [
    for net in openstack_compute_instance_v2.n8n.network :
    net.fixed_ip_v4 if net.name == "Ext-Net"
  ][0]
}

output "tailscale_hostname" {
  value = "n8n-server-ovh"
}

output "next_steps" {
  value = <<-EOT
    Instancia OVH creada. Próximos pasos:
    1. Esperar ~2 min para cloud-init
    2. Verificar en Headscale: ssh user@VPS "tailscale status"
    3. Anotar IP Headscale y configurar GitHub Secret N8N_SERVER_IP
    4. GitHub Actions desplegará n8n en cada push a main
  EOT
}
