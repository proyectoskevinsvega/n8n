#!/bin/bash
# =============================================================================
# scripts/start.sh — Arrancar el stack de n8n
#
# Verifica la conexión a PostgreSQL y Redis externos antes de arrancar.
# Hace polling del health check hasta que n8n responde.
# =============================================================================

set -uo pipefail

# ── Colores ──────────────────────────────────────────────────────────────────

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; CYAN='\033[0;36m'; NC='\033[0m'
info()  { echo -e "${GREEN}[n8n]${NC} $*"; }
warn()  { echo -e "${YELLOW}[n8n]${NC} $*"; }
error() { echo -e "${RED}[n8n]${NC} $*" >&2; }

# ── Cargar .env ───────────────────────────────────────────────────────────────

if [ ! -f .env ]; then
  error ".env no encontrado. Ejecuta: cp env.example .env && nano .env"
  exit 1
fi

while IFS= read -r line; do
  [[ "$line" =~ ^#|^[[:space:]]*$ ]] && continue
  [[ "$line" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]] && export "$line" 2>/dev/null || true
done < .env

# ── Validar variables obligatorias ────────────────────────────────────────────

REQUIRED_VARS=(POSTGRES_HOST POSTGRES_DB POSTGRES_USER POSTGRES_PASSWORD
               REDIS_HOST N8N_HOST N8N_ENCRYPTION_KEY WEBHOOK_URL)

missing=0
for var in "${REQUIRED_VARS[@]}"; do
  if [ -z "${!var:-}" ]; then
    error "Variable obligatoria no definida: $var"
    missing=$((missing + 1))
  fi
done
[ "$missing" -gt 0 ] && exit 1

# ── Detectar docker compose ───────────────────────────────────────────────────

if docker compose version >/dev/null 2>&1; then
  COMPOSE="docker compose"
elif docker-compose version >/dev/null 2>&1; then
  COMPOSE="docker-compose"
else
  error "docker compose no encontrado. Instala Docker con el plugin compose."
  exit 1
fi

# ── Verificar conectividad a PostgreSQL externo ───────────────────────────────

info "Verificando conexión a PostgreSQL (${POSTGRES_HOST}:${POSTGRES_PORT:-5432})..."
if ! nc -zw3 "${POSTGRES_HOST}" "${POSTGRES_PORT:-5432}" 2>/dev/null; then
  error "No se puede conectar a PostgreSQL en ${POSTGRES_HOST}:${POSTGRES_PORT:-5432}"
  error "Verifica que el servidor PostgreSQL está corriendo y es alcanzable."
  exit 1
fi
info "PostgreSQL alcanzable"

# ── Verificar conectividad a Redis externo ────────────────────────────────────

info "Verificando conexión a Redis (${REDIS_HOST}:${REDIS_PORT:-6379})..."
if ! nc -zw3 "${REDIS_HOST}" "${REDIS_PORT:-6379}" 2>/dev/null; then
  error "No se puede conectar a Redis en ${REDIS_HOST}:${REDIS_PORT:-6379}"
  error "Verifica que el servidor Redis está corriendo y es alcanzable."
  exit 1
fi
info "Redis alcanzable"

# ── Arrancar el stack ─────────────────────────────────────────────────────────

info "Arrancando n8n (${N8N_WORKER_REPLICAS:-2} worker(s))..."
$COMPOSE up -d --remove-orphans

# ── Esperar a que n8n responda ────────────────────────────────────────────────

N8N_URL="http://localhost:${N8N_PORT:-5678}/healthz"
MAX_WAIT=120
elapsed=0

info "Esperando que n8n esté listo..."
until curl -sf "$N8N_URL" >/dev/null 2>&1; do
  if [ "$elapsed" -ge "$MAX_WAIT" ]; then
    error "n8n no respondió después de ${MAX_WAIT}s"
    error "Revisa los logs: make logs"
    exit 1
  fi
  sleep 3
  elapsed=$((elapsed + 3))
done

# ── Resumen ───────────────────────────────────────────────────────────────────

echo ""
info "─────────────────────────────────────────"
info "n8n listo (${elapsed}s)"
info ""
info "  Editor:    ${N8N_PROTOCOL:-https}://${N8N_HOST}"
info "  Local:     http://localhost:${N8N_PORT:-5678}"
info "  Workers:   ${N8N_WORKER_REPLICAS:-2} activos"
info "─────────────────────────────────────────"
echo ""
