.PHONY: help build up down logs test clean minikube-setup argocd-setup

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build the application Docker image
	cd app && docker build -t devops-sample-app:latest .

up: ## Start all services with Docker Compose
	docker-compose up -d

down: ## Stop all services
	docker-compose down

logs: ## View logs from all services
	docker-compose logs -f

test: ## Run tests
	cd app && npm test

clean: ## Clean up Docker resources
	docker-compose down -v
	docker system prune -f

minikube-setup: ## Set up Minikube and deploy
	@chmod +x scripts/setup-minikube.sh
	@./scripts/setup-minikube.sh

argocd-setup: ## Set up Argo CD
	@chmod +x scripts/setup-argocd.sh
	@./scripts/setup-argocd.sh

incident: ## Run incident simulation
	@chmod +x scripts/incident-simulation.sh
	@./scripts/incident-simulation.sh

setup: ## Run main setup script
	@chmod +x setup.sh
	@./setup.sh

