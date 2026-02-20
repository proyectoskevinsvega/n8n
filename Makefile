# =============================================================================
# Makefile — n8n con workers escalables
# Uso: make <target>        Opciones: make help
# =============================================================================

-include .env
export

COMPOSE_CMD := $(shell docker compose version >/dev/null 2>&1 && echo "docker compose" || echo "docker-compose")
N          ?= 2
CYAN       := \033[0;36m
GREEN      := \033[0;32m
NC         := \033[0m

.DEFAULT_GOAL := help

.PHONY: help
help: ## Mostrar esta ayuda
	@echo ""
	@printf "$(CYAN)  n8n — Workers escalables con PostgreSQL/Redis externos$(NC)\n"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*##' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*##"}; {printf "  $(GREEN)%-18s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "  Ejemplo: make scale N=3"
	@echo ""

# ── Ciclo de vida ─────────────────────────────────────────────────────────────

.PHONY: start
start: ## Arrancar n8n + workers (verifica PG/Redis antes)
	@chmod +x ./scripts/start.sh
	@./scripts/start.sh

.PHONY: stop
stop: ## Parar todos los servicios
	@printf "$(CYAN)Parando n8n...$(NC)\n"
	@$(COMPOSE_CMD) down

.PHONY: restart
restart: stop start ## Reiniciar el stack completo

.PHONY: update
update: ## Actualizar imagen de n8n y reiniciar rolling
	@printf "$(CYAN)Actualizando n8n...$(NC)\n"
	@$(COMPOSE_CMD) pull
	@$(COMPOSE_CMD) up -d --no-deps --remove-orphans n8n
	@sleep 5
	@$(COMPOSE_CMD) up -d --no-deps --remove-orphans n8n-worker
	@printf "$(GREEN)Actualización completada$(NC)\n"

# ── Escalado ──────────────────────────────────────────────────────────────────

.PHONY: scale
scale: ## Escalar workers: make scale N=3
	@chmod +x ./scripts/scale-workers.sh
	@./scripts/scale-workers.sh $(N)

# ── Verificación ──────────────────────────────────────────────────────────────

.PHONY: verify
verify: ## Verificar conectividad, health y workers
	@chmod +x ./scripts/verify.sh
	@./scripts/verify.sh

.PHONY: status
status: ## Ver estado de los contenedores
	@$(COMPOSE_CMD) ps

# ── Logs ──────────────────────────────────────────────────────────────────────

.PHONY: logs
logs: ## Ver logs de n8n-main en tiempo real
	@$(COMPOSE_CMD) logs -f --tail=100 n8n

.PHONY: logs-worker
logs-worker: ## Ver logs de todos los workers
	@$(COMPOSE_CMD) logs -f --tail=100 n8n-worker

.PHONY: logs-all
logs-all: ## Ver logs de todos los servicios
	@$(COMPOSE_CMD) logs -f --tail=50

# ── Acceso ────────────────────────────────────────────────────────────────────

.PHONY: shell
shell: ## Abrir shell en el contenedor n8n-main
	@docker exec -it n8n-main sh

.PHONY: urls
urls: ## Mostrar URLs de acceso
	@echo ""
	@printf "$(CYAN)  Editor:$(NC)  https://$(N8N_HOST)\n"
	@printf "$(CYAN)  Local:$(NC)   http://localhost:$(N8N_PORT)\n"
	@echo ""

# ── Limpieza ──────────────────────────────────────────────────────────────────

.PHONY: clean
clean: ## Parar y eliminar contenedores (conserva volúmenes)
	@printf "$(CYAN)¿Eliminar contenedores? Los volúmenes se conservan. [s/N]: $(NC)"
	@read -r confirm; \
	if [ "$$confirm" = "s" ] || [ "$$confirm" = "S" ]; then \
	  $(COMPOSE_CMD) down --remove-orphans; \
	  printf "$(GREEN)Contenedores eliminados$(NC)\n"; \
	else \
	  echo "Cancelado."; \
	fi
