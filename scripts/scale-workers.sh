#!/bin/bash
# =============================================================================
# scripts/scale-workers.sh — Escalar workers de n8n en caliente
#
# Uso:
#   ./scripts/scale-workers.sh 3      # escalar a 3 workers
#   make scale N=3
#
# Los workers se añaden/eliminan sin interrumpir el proceso principal.
# =============================================================================

set -uo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; CYAN='\033[0;36m'; NC='\033[0m'
info()  { echo -e "${GREEN}[scale]${NC} $*"; }
warn()  { echo -e "${YELLOW}[scale]${NC} $*"; }
error() { echo -e "${RED}[scale]${NC} $*" >&2; }

# ── Argument ──────────────────────────────────────────────────────────────────

N="${1:-}"
if [ -z "$N" ] || ! [[ "$N" =~ ^[0-9]+$ ]] || [ "$N" -lt 1 ]; then
  error "Uso: $0 <número de workers>"
  error "Ejemplo: $0 3"
  exit 1
fi

# ── Detectar docker compose ───────────────────────────────────────────────────

if docker compose version >/dev/null 2>&1; then
  COMPOSE="docker compose"
elif docker-compose version >/dev/null 2>&1; then
  COMPOSE="docker-compose"
else
  error "docker compose no encontrado."
  exit 1
fi

# ── Estado actual ─────────────────────────────────────────────────────────────

current=$($COMPOSE ps --filter "name=n8n-worker" -q 2>/dev/null | wc -l | tr -d ' ')
info "Workers actuales: ${current:-0} → objetivo: $N"

# ── Escalar ───────────────────────────────────────────────────────────────────

info "Escalando n8n-worker a $N réplica(s)..."
$COMPOSE up -d --no-recreate --scale n8n-worker="$N"

# ── Esperar a que los workers estén healthy ───────────────────────────────────

sleep 5

echo ""
info "Estado de los workers:"
$COMPOSE ps --filter "name=n8n-worker" --format "table {{.Name}}\t{{.Status}}\t{{.RunningFor}}"

echo ""
new_count=$($COMPOSE ps --filter "name=n8n-worker" -q 2>/dev/null | wc -l | tr -d ' ')
info "Workers activos: ${new_count}"

if [ "$new_count" -eq "$N" ]; then
  info "Escalado completado correctamente"
else
  warn "Se esperaban $N workers pero hay $new_count. Revisa: make logs-worker"
fi
