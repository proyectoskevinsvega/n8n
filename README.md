# n8n — Producción escalable con workers

Configuración profesional de n8n en modo **queue** con workers horizontalmente escalables.

- 🏗️ **Infraestructura**: Terraform para AWS, Azure, OVHcloud
- 🐳 **Contenedores**: Docker Compose con n8n-main + n8n-workers
- 🗄️ **Almacenamiento**: PostgreSQL y Redis externos
- 🔐 **Networking**: Tailscale/Headscale para acceso seguro

---

## Estructura del Proyecto

```
n8n/
├── README.md                  ← Este archivo
├── docker-compose.yml         ← n8n-main + n8n-worker(s)
├── env.example                ← plantilla documentada
├── .env                       ← tu configuración (git ignorada)
├── Makefile                   ← comandos operativos
│
├── scripts/
│   ├── start.sh               ← arrancar con validación previa
│   ├── scale-workers.sh       ← escalar workers en caliente
│   └── verify.sh              ← verificar el stack completo
│
├── docker-compose/            ← configuraciones upstream de n8n
├── docker-caddy/              ← proxy inverso + HTTPS
├── kubernetes/                ← manifiestos Kubernetes (opcional)
│
└── terraform/                 ← 🚀 Infraestructura como código
    ├── README.md              ← guía de Terraform
    ├── cloud-init.sh          ← script de inicialización VM
    ├── aws/                   ← EC2 en AWS
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── terraform.tfvars   ← editar con tus datos
    ├── azure/                 ← VM en Azure
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── terraform.tfvars   ← editar con tus datos
    └── ovhcloud/              ← Instancia en OVHcloud
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── terraform.tfvars   ← editar con tus datos
```

---

## Arquitectura

```
Internet
    │
    ▼
Proxy inverso (Caddy/Nginx + TLS)
    │
    ├─ n8n-main  ← UI, webhooks, scheduler
    │             (N8N_DISABLE_PRODUCTION_MAIN_PROCESS=true)
    │
    └─ n8n-worker × N  ← ejecutan los workflows de la cola
         │
         ├── PostgreSQL externo  (almacenamiento)
         └── Redis externo       (cola de trabajos)

         ↓ (Acceso seguro)

Headscale/Tailscale ← Red privada (100.64.x.x)
```

> El proceso main **no ejecuta workflows** — solo gestiona la UI, los webhooks y el scheduler. Los workers consumen la cola de Redis y ejecutan los flujos. Esto evita que la UI se congele con ejecuciones pesadas.

---

## 🚀 Despliegue con Terraform (Infraestructura)

### Paso 1: Provisionar la VPS

Elige tu proveedor cloud:

```bash
cd terraform/aws      # o azure/ u ovhcloud/
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

Este paso:
- ✅ Crea una VM con Docker preinstalado
- ✅ Instala Tailscale y conecta a tu red Headscale
- ✅ Configura firewall (UFW) — solo SSH + WireGuard
- ✅ Genera IP privada Headscale (100.64.x.x)

**Después del apply:**
```bash
terraform output   # mostrar IP pública y DNS
```

Espera ~2 min para que cloud-init termine, luego verifica en Headscale:
```bash
ssh ubuntu@<IP-pública> "tailscale status"
```

### Paso 2: Configurar Headscale

Anota la IP Headscale del servidor (ej: `100.64.0.5`):
```bash
# En tu repo GitHub
# Settings > Secrets > New repository secret
# N8N_SERVER_IP = 100.64.0.5
```

---

## 📦 Instalación de n8n en la VPS

### Opción A: Despliegue manual (SSH + git)

```bash
# 1. Conectar a la VPS (via Tailscale o IP pública)
ssh ubuntu@<tailscale-ip>

# 2. Clonar el repositorio
git clone https://github.com/tu-usuario/repo.git
cd repo/n8n

# 3. Configurar variables de entorno
cp env.example .env
nano .env

# Editar PostgreSQL y Redis (si están en otra VPS vía Headscale):
# POSTGRES_HOST=100.64.0.x
# REDIS_HOST=100.64.0.y

# 4. Arrancar
make start
make verify
```

### Opción B: Despliegue automático (GitHub Actions)

Configura un workflow en GitHub Actions que:
1. Conecte vía Tailscale (usando la secret `N8N_SERVER_IP`)
2. Clone el repositorio
3. Ejecute `docker compose pull && docker compose up -d`

Ejemplo:
```yaml
# .github/workflows/deploy-n8n.yml
name: Deploy n8n

on:
  push:
    branches: [main]
    paths:
      - 'n8n/**'

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to n8n server
        uses: tailscale/github-action@v2
        with:
          authkey: ${{ secrets.TAILSCALE_AUTHKEY }}
          version: 1.73.0
      - name: SSH and deploy
        run: |
          ssh -o StrictHostKeyChecking=no ubuntu@${{ secrets.N8N_SERVER_IP }} \
            "cd repo/n8n && git pull && make start"
```

---

## 📋 Inicio rápido (local)

Si prefieres probar localmente:

```bash
# 1. Configurar variables (PostgreSQL y Redis externos)
cp env.example .env
nano .env

# 2. Arrancar (valida conexiones antes de subir)
make start

# 3. Verificar que todo funciona
make verify
```

Acceso: `https://<N8N_HOST>` ó `http://localhost:5678`

---

## 📈 Escalar workers

```bash
make scale N=3     # escalar a 3 workers
make scale N=1     # reducir a 1 worker
make status        # ver contenedores activos
```

Los workers se añaden/eliminan sin interrumpir el proceso principal ni los workflows en ejecución.

---

## 🔗 Networking (Headscale/Tailscale)

**¿Por qué Headscale?**
- Red privada entre todos tus servidores (VPS, PostgreSQL, Redis, etc.)
- Sin exponer puertos públicos
- Latencia baja
- Encriptación WireGuard

**Acceso a n8n:**
```bash
# Dentro de tu VPN Tailscale:
http://100.64.0.5:5678   # IP Headscale de la VPS

# O con hostname:
http://n8n-server-aws:5678
```

**Acceso a PostgreSQL/Redis:**
```bash
# Desde la VPS (via Tailscale):
psql -h 100.64.0.x -U n8n_user n8n
redis-cli -h 100.64.0.y
```

---

## 📋 Comandos disponibles

```bash
make start          # arrancar el stack
make stop           # parar
make restart        # reiniciar
make update         # actualizar imagen (rolling: main → workers)
make scale N=3      # escalar a N workers
make verify         # verificar conectividad, health y workers
make status         # estado de contenedores
make logs           # logs de n8n-main en tiempo real
make logs-worker    # logs de todos los workers
make logs-all       # logs de todos los servicios
make shell          # shell interactivo en n8n-main
make urls           # mostrar URLs de acceso
```

---

## Variables de entorno clave

| Variable | Descripción | Obligatoria |
|---|---|---|
| `POSTGRES_HOST` | IP del servidor PostgreSQL | ✅ |
| `POSTGRES_DB` / `POSTGRES_USER` / `POSTGRES_PASSWORD` | Credenciales PG | ✅ |
| `REDIS_HOST` | IP del servidor Redis | ✅ |
| `REDIS_PASSWORD` | Contraseña Redis | ✅ |
| `N8N_HOST` | Dominio de n8n | ✅ |
| `N8N_ENCRYPTION_KEY` | Clave de cifrado (nunca cambiar en prod) | ✅ |
| `WEBHOOK_URL` | URL pública para webhooks | ✅ |
| `N8N_WORKER_REPLICAS` | Número de workers iniciales | por defecto: 2 |

> Genera un encryption key seguro: `openssl rand -hex 32`

---

## Requisitos del servidor PostgreSQL externo

Crear usuario y base de datos:

```sql
CREATE DATABASE n8n;
CREATE USER n8n_user WITH ENCRYPTED PASSWORD 'password-seguro';
GRANT ALL PRIVILEGES ON DATABASE n8n TO n8n_user;
-- PostgreSQL 15+:
GRANT ALL ON SCHEMA public TO n8n_user;
```

Permitir conexión desde la IP del servidor de n8n en `pg_hba.conf`:
```
host  n8n  n8n_user  <IP-servidor-n8n>/32  scram-sha-256
```

---

## Seguridad

| Punto | Configuración recomendada |
|---|---|
| TLS | Proxy inverso (Caddy/Nginx) maneja HTTPS. n8n interno en HTTP |
| Puertos | Solo 5678 expuesto localmente — proxy inverso en 443 |
| `.env` | En `.gitignore`. Nunca subirlo al repositorio |
| `N8N_ENCRYPTION_KEY` | Generar una vez con `openssl rand -hex 32`. No cambiar después |
| Contraseñas | Mínimo 32 caracteres, sin caracteres especiales en YAML |
| Red | Idealmente acceso al PG/Redis via Headscale/VPN privada |

---

## 🔧 Troubleshooting

### Terraform

**Error: "Acceso denegado a AWS/Azure/OVH"**
```bash
# Verifica que las credenciales estén configuradas:
# AWS
echo $AWS_ACCESS_KEY_ID

# Azure
echo $ARM_CLIENT_ID

# OVHcloud
echo $OVH_APPLICATION_KEY
```

**Error: "terraform.tfvars no encontrado"**
```bash
# Edita el archivo con tus credenciales
cd terraform/aws  # o azure/ u ovhcloud/
cp ../README.md .  # copiar README para ver ejemplos
nano terraform.tfvars
```

**La VM no inicia cloud-init**
```bash
# SSH a la VPS e inspecciona los logs
ssh ubuntu@<IP-pública>
tail -50 /var/log/cloud-init-n8n.log

# Verifica que Tailscale se conectó:
tailscale status
```

**Tailscale no se conecta a Headscale**
```bash
# En la VPS, verifica conectividad:
curl -I https://headscale.tudominio.com
tailscale debug stat
```

### n8n

**n8n no arranca**
```bash
make logs          # ver por qué falla
make verify        # verificar conectividad con PG y Redis
```

**Workers no procesan ejecuciones**
```bash
make logs-worker   # revisar errores en workers
make scale N=2     # reiniciar con 2 workers
```

**No se puede conectar a PostgreSQL externo**
```bash
nc -zv $POSTGRES_HOST 5432   # verificar puerto TCP
# Revisar pg_hba.conf en el servidor PostgreSQL
# Revisar firewall: ufw allow from <IP-n8n> to any port 5432
```

**No se puede conectar a Redis externo**
```bash
nc -zv $REDIS_HOST 6379
# Revisar redis.conf: bind 0.0.0.0 o la IP específica
# Revisar firewall: ufw allow from <IP-n8n> to any port 6379
```

**Encryption key perdida**
> Si pierdes la `N8N_ENCRYPTION_KEY`, las credenciales guardadas en n8n quedarán inaccesibles. Guárdalas en un lugar seguro (Vault, password manager).

---

## 📚 Referencias

- [Terraform — Infraestructura](./terraform/README.md)
- [n8n — Documentación oficial](https://docs.n8n.io/)
- [Headscale — VPN de código abierto](https://github.com/juanfont/headscale)
- [Docker Compose — Documentación](https://docs.docker.com/compose/)
