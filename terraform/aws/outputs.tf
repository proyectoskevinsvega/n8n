# =============================================================================
# terraform/aws/outputs.tf
# =============================================================================

output "instance_id" {
  value = aws_instance.n8n.id
}

output "public_ip" {
  description = "IP pública EC2 (para SSH inicial)"
  value       = aws_instance.n8n.public_ip
}

output "private_ip" {
  value = aws_instance.n8n.private_ip
}

output "tailscale_hostname" {
  value = "n8n-server-aws"
}

output "next_steps" {
  value = <<-EOT
    EC2 creada. Próximos pasos:
    1. Esperar ~2 min para cloud-init
    2. Verificar en Headscale: ssh user@VPS "tailscale status"
    3. Anotar IP Headscale y configurar GitHub Secret N8N_SERVER_IP
    4. GitHub Actions desplegará n8n en cada push a main
  EOT
}
