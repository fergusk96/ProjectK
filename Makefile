# Local development for ProjectK.
#
#   make          start everything (Supabase, backend, Grafana)
#   make down     stop everything
#   make help     list all commands

.DEFAULT_GOAL := up
.PHONY: help up down restart env logs ps test check-docker

# Use the machine's native architecture for every image. A global
# DOCKER_DEFAULT_PLATFORM=linux/amd64 (e.g. in ~/.zshrc) forces emulated Intel
# images on Apple Silicon, which crashes Supabase's Realtime service.
unexport DOCKER_DEFAULT_PLATFORM

SUPABASE_ENV := .env.supabase
# Generated Supabase keys first, then your own .env (if any) so it can override them.
ENV_FILES := --env-file $(SUPABASE_ENV) $(if $(wildcard .env),--env-file .env)
COMPOSE := docker compose $(ENV_FILES)

help: ## List the available commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  make %-10s %s\n", $$1, $$2}'

up: check-docker ## Start Supabase, write its keys, then build and start the backend and Grafana
	supabase start
	@./scripts/supabase-env.sh $(SUPABASE_ENV)
	$(COMPOSE) up --build -d
	@echo ""
	@echo "  Backend          http://localhost:8080/hello"
	@echo "  Grafana          http://localhost:3000"
	@echo "  Supabase Studio  http://localhost:54323"
	@echo ""
	@echo "  Follow logs with: make logs"

down: ## Stop the backend, Grafana and Supabase
	-@[ -f $(SUPABASE_ENV) ] && $(COMPOSE) down || docker compose down
	supabase stop

restart: down up ## Stop and start everything again

env: ## Regenerate .env.supabase from the running Supabase stack
	@./scripts/supabase-env.sh $(SUPABASE_ENV)

logs: ## Follow backend and Grafana logs
	$(COMPOSE) logs -f

ps: ## Show running containers
	$(COMPOSE) ps

test: ## Run the backend tests
	cd backend && ./gradlew test

check-docker:
	@docker info > /dev/null 2>&1 || { \
	  echo "Docker isn't running. Start it first, e.g. 'colima start'."; \
	  echo "If it still fails, your shell's DOCKER_HOST may point at the wrong socket: try 'unset DOCKER_HOST'."; \
	  exit 1; }
