# Makefile for CEC Frontend Docker operations

# Variables
DOCKER_COMPOSE = docker-compose
DOCKER = docker
PROJECT_NAME = cec_frontend
IMAGE_NAME = cec_frontend
TAG = latest

# Default target
.PHONY: help
help: ## Show this help message
	@echo "Available commands:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Development commands
.PHONY: dev
dev: ## Start development environment
	$(DOCKER_COMPOSE) --profile dev up frontend-dev

.PHONY: dev-build
dev-build: ## Build and start development environment
	$(DOCKER_COMPOSE) --profile dev up --build frontend-dev

.PHONY: dev-down
dev-down: ## Stop development environment
	$(DOCKER_COMPOSE) --profile dev down

# Production commands
.PHONY: up
up: ## Start production environment
	$(DOCKER_COMPOSE) up -d frontend

.PHONY: build
build: ## Build production image
	$(DOCKER_COMPOSE) build frontend

.PHONY: up-build
up-build: ## Build and start production environment
	$(DOCKER_COMPOSE) up --build -d frontend

.PHONY: down
down: ## Stop all services
	$(DOCKER_COMPOSE) down

.PHONY: restart
restart: ## Restart production services
	$(DOCKER_COMPOSE) restart frontend

# Utility commands
.PHONY: logs
logs: ## Show logs
	$(DOCKER_COMPOSE) logs -f frontend

.PHONY: logs-dev
logs-dev: ## Show development logs
	$(DOCKER_COMPOSE) --profile dev logs -f frontend-dev

.PHONY: shell
shell: ## Access production container shell
	$(DOCKER_COMPOSE) exec frontend sh

.PHONY: shell-dev
shell-dev: ## Access development container shell
	$(DOCKER_COMPOSE) --profile dev exec frontend-dev sh

.PHONY: ps
ps: ## Show running containers
	$(DOCKER_COMPOSE) ps

.PHONY: top
top: ## Show running processes
	$(DOCKER_COMPOSE) top

# Cleanup commands
.PHONY: clean
clean: ## Remove containers and images
	$(DOCKER_COMPOSE) down --rmi all --volumes --remove-orphans

.PHONY: clean-all
clean-all: ## Remove everything including unused resources
	$(DOCKER_COMPOSE) down --rmi all --volumes --remove-orphans
	$(DOCKER) system prune -af --volumes

.PHONY: prune
prune: ## Remove unused Docker resources
	$(DOCKER) system prune -f

# Health check
.PHONY: health
health: ## Check service health
	$(DOCKER_COMPOSE) ps
	@echo "\nChecking frontend health..."
	@curl -f http://localhost:3000/health || echo "Health check failed"

# Build specific targets
.PHONY: build-prod
build-prod: ## Build production image with tag
	$(DOCKER) build -t $(IMAGE_NAME):$(TAG) -t $(IMAGE_NAME):latest .

.PHONY: build-dev
build-dev: ## Build development image
	$(DOCKER) build -f Dockerfile.dev -t $(IMAGE_NAME):dev .

.PHONY: build-debug
build-debug: ## Build with verbose output for debugging
	$(DOCKER_COMPOSE) build --no-cache --progress=plain frontend

# Quick commands for common workflows
.PHONY: fresh-start
fresh-start: clean up-build ## Clean everything and start fresh

.PHONY: fresh-dev
fresh-dev: clean dev-build ## Clean everything and start fresh development

# Environment info
.PHONY: info
info: ## Show environment information
	@echo "Project: $(PROJECT_NAME)"
	@echo "Image: $(IMAGE_NAME):$(TAG)"
	@echo "Docker version:"
	@$(DOCKER) --version
	@echo "Docker Compose version:"
	@$(DOCKER_COMPOSE) --version