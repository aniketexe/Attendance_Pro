.PHONY: help up down build migrate seed logs restart clean ps

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

up: ## Start all services (build if needed)
	docker compose up -d --build

down: ## Stop all services
	docker compose down

build: ## Rebuild all images
	docker compose build --no-cache

migrate: ## Run database migrations
	docker compose --profile tools run --rm migrate node src/migrations/run.js

seed: ## Load demo seed data
	docker compose --profile tools run --rm migrate node src/seeds/run.js

setup: migrate seed ## Run migrations and seed demo data (first-time setup)

logs: ## Tail logs from all services
	docker compose logs -f

restart: ## Restart all services
	docker compose restart

ps: ## Show running containers
	docker compose ps

clean: ## Stop services and remove volumes (DESTROYS DATA)
	docker compose down -v
