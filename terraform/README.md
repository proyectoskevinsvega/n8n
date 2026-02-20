# Terraform — Servidor n8n

Configuraciones de Terraform para aprovisionar el servidor n8n en Azure, AWS u OVHcloud. La VM se instala con Docker y Tailscale, conectada a tu servidor Headscale.

## Estructura

```
terraform/
├── cloud-init.sh      ← Docker + Tailscale + UFW (compartido)
├── azure/             ← VM Azure
├── aws/               ← EC2 AWS
└── ovhcloud/          ← Instancia OpenStack
```

## Credenciales

### Azure
```bash
export ARM_CLIENT_ID=".."   ARM_CLIENT_SECRET=".."
export ARM_TENANT_ID=".."   ARM_SUBSCRIPTION_ID=".."
```

### AWS
```bash
export AWS_ACCESS_KEY_ID=".."   AWS_SECRET_ACCESS_KEY=".."
```

### OVHcloud
```bash
export OVH_APPLICATION_KEY=".."  OVH_APPLICATION_SECRET=".."  OVH_CONSUMER_KEY=".."
source ~/openrc.sh   # descargado desde el panel de OVH
```

## terraform.tfvars (por proveedor)

### Azure
```hcl
ssh_public_key     = "ssh-rsa AAAA..."
headscale_url      = "https://headscale.tudominio.com"
headscale_auth_key = "tu-pre-auth-key"
```

### AWS
```hcl
key_name           = "mi-keypair"
headscale_url      = "https://headscale.tudominio.com"
headscale_auth_key = "tu-pre-auth-key"
```

### OVHcloud
```hcl
project_id         = "abc123"
keypair_name       = "mi-keypair-ovh"
headscale_url      = "https://headscale.tudominio.com"
headscale_auth_key = "tu-pre-auth-key"
```

> ⚠️ `terraform.tfvars` está en `.gitignore`. Nunca subirlo al repositorio.

## Uso

```bash
cd terraform/azure   # o aws/, ovhcloud/
terraform init
terraform plan  -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
terraform output
```

## Después del apply

1. Esperar ~2 min para que `cloud-init` termine
2. Verificar en Headscale: `ssh ubuntu@<VPS> "tailscale status"`
3. Anotar la IP Headscale (`100.64.x.x`) del servidor
4. Añadir esa IP como `N8N_SERVER_IP` en GitHub Secrets
5. Hacer push a `main` — GitHub Actions desplegará n8n automáticamente
