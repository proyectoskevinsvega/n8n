#!/bin/bash
# =============================================================================
# scripts/verify.sh — Verificar el stack de n8n
#
# Comprueba:
#   1. Conectividad TCP a PostgreSQL externo
#   2. Conectividad TCP a Redis externo
#   3. Health endpoint de n8n (/healthz)
#   4. Número de workers activos
#   5. Ejecuciones en cola (via API de n8n)
# =============================================================================

set -uo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; CYAN='\033[0;36m'; NC='\033[0m'

pass() { echo -e "  ${GREEN}✓${NC} $*"; }
fail() { echo -e "  ${RED}✗${NC} $*"; FAILURES=$((FAILURES + 1)); }
warn() { echo -e "  ${YELLOW}⚠${NC} $*"; }
head() { echo -e "\n${CYAN}$*${NC}"; }

FAILURES=0

# ── Cargar .env ───────────────────────────────────────────────────────────────

if [ -f .env ]; then
  while IFS= read -r line; do
    [[ "$line" =~ ^#|^[[:space:]]*$ ]] && continue
    [[ "$line" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]] && export "$line" 2>/dev/null || true
  done < .env
fi

# ── Detectar compose ─────────────────────────────────────────────────────────

if docker compose version >/dev/null 2>&1; then
  COMPOSE="docker compose"
else
  COMPOSE="docker-compose"
fi

# ── 1. PostgreSQL externo ─────────────────────────────────────────────────────

head "[1/5] PostgreSQL externo (${POSTGRES_HOST:-?}:${POSTGRES_PORT:-5432})"
if nc -zw3 "${POSTGRES_HOST:-localhost}" "${POSTGRES_PORT:-5432}" 2>/dev/null; then
  pass "Puerto alcanzable"
else
  fail "Puerto no alcanzable — verifica IP y firewall"
fi

# ── 2. Redis externo ──────────────────────────────────────────────────────────

head "[2/5] Redis externo (${REDIS_HOST:-?}:${REDIS_PORT:-6379})"
if nc -zw3 "${REDIS_HOST:-localhost}" "${REDIS_PORT:-6379}" 2>/dev/null; then
  pass "Puerto alcanzable"
else
  fail "Puerto no alcanzable — verifica IP y firewall"
fi

# ── 3. Health check de n8n ────────────────────────────────────────────────────

head "[3/5] n8n — Health check"
N8N_URL="http://localhost:${N8N_PORT:-5678}/healthz"
HTTP_CODE=$(curl -so /dev/null -w "%{http_code}" "$N8N_URL" 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
  pass "Health check OK ($N8N_URL)"
elif [ "$HTTP_CODE" = "000" ]; then
  fail "No responde — ¿está corriendo? make start"
else
  fail "Health check devolvió HTTP $HTTP_CODE"
fi

# ── 4. Workers activos ────────────────────────────────────────────────────────

head "[4/5] Workers activos"
worker_count=$($COMPOSE ps --filter "name=n8n-worker" -q 2>/dev/null | wc -l | tr -d ' ')
expected="${N8N_WORKER_REPLICAS:-2}"
if [ "$worker_count" -eq "$expected" ]; then
  pass "$worker_count worker(s) activos (esperados: $expected)"
elif [ "$worker_count" -gt 0 ]; then
  warn "$worker_count worker(s) activos (esperados: $expected) — usa 'make scale N=$expected'"
else
  fail "No hay workers activos — usa 'make start'"
fi

# ── 5. Ejecuciones en cola (API n8n) ─────────────────────────────────────────

head "[5/5] Cola de ejecuciones (API)"
QUEUE_STATS=$(curl -sf "http://localhost:${N8N_PORT:-5678}/api/v1/executions?status=running&limit=5" \
  -H "Content-Type: application/json" 2>/dev/null || echo "")

if [ -n "$QUEUE_STATS" ]; then
  running=$(echo "$QUEUE_STATS" | grep -o '"count":[0-9]*' | head -1 | cut -d: -f2 || echo "?")
  pass "API respondió — ejecuciones activas: ${running:-?}"
else
  warn "No se pudo consultar la API (normal si Basic Auth está activo)"
fi

# ── Resumen ───────────────────────────────────────────────────────────────────

echo ""
echo "──────────────────────────────────────────"
if [ "$FAILURES" -eq 0 ]; then
  echo -e "${GREEN}✓ Todo OK — n8n funcionando correctamente${NC}"
else
  echo -e "${RED}✗ ${FAILURES} check(s) fallaron${NC}"
fi
echo "──────────────────────────────────────────"
echo ""

[ "$FAILURES" -eq 0 ] || exit 1
