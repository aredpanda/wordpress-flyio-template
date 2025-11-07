.PHONY: help local-up local-down local-logs local-clean deploy-web deploy-db deploy-all status-web status-db logs-web logs-db secrets-web secrets-db

# Default app names - update these to match your Fly.io app names
WEB_APP ?= your-wordpress-app
DB_APP ?= your-wordpress-db

# Database credentials - update these or set via environment variables
DB_USER ?= wordpress
DB_PASSWORD ?= wordpress
DB_NAME ?= wordpress
DB_ROOT_PASSWORD ?= rootpassword

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Local Development:'
	@echo '  make local-up          Start WordPress and database locally'
	@echo '  make local-down        Stop local services'
	@echo '  make local-logs        View local service logs'
	@echo '  make local-clean       Remove local volumes and containers'
	@echo ''
	@echo 'Deployment:'
	@echo '  make deploy-web        Deploy WordPress app to Fly.io'
	@echo '  make deploy-db         Deploy database app to Fly.io'
	@echo '  make deploy-all        Deploy both apps to Fly.io'
	@echo ''
	@echo 'Status & Logs:'
	@echo '  make status-web        Check WordPress app status'
	@echo '  make status-db         Check database app status'
	@echo '  make logs-web          View WordPress app logs'
	@echo '  make logs-db           View database app logs'
	@echo ''
	@echo 'Configuration:'
	@echo '  make secrets-web       Set WordPress secrets on Fly.io'
	@echo '  make secrets-db        Set database secrets on Fly.io'
	@echo ''
	@echo 'Variables:'
	@echo '  WEB_APP               WordPress app name (default: $(WEB_APP))'
	@echo '  DB_APP                Database app name (default: $(DB_APP))'

# Local Development
local-up: ## Start WordPress and database locally
	@echo "Starting local WordPress and database..."
	docker-compose up -d
	@echo "WordPress available at http://localhost:8080"
	@echo "Database available at localhost:3306"

local-down: ## Stop local services
	@echo "Stopping local services..."
	docker-compose down

local-logs: ## View local service logs
	docker-compose logs -f

local-clean: ## Remove local volumes and containers
	@echo "Removing local volumes and containers..."
	docker-compose down -v
	@echo "Local data cleaned"

# Deployment
deploy-web: ## Deploy WordPress app to Fly.io
	@echo "Deploying WordPress app to Fly.io..."
	cd web && flyctl deploy --app $(WEB_APP)
	@echo "WordPress deployed! Run 'make secrets-web' if you haven't set secrets yet."

deploy-db: ## Deploy database app to Fly.io
	@echo "Deploying database app to Fly.io..."
	cd db && flyctl deploy --app $(DB_APP)
	@echo "Database deployed! Run 'make secrets-db' if you haven't set secrets yet."

deploy-all: deploy-db deploy-web ## Deploy both apps to Fly.io
	@echo ""
	@echo "Both apps deployed!"
	@echo "Don't forget to run 'make secrets-web' to configure WordPress database connection."

# Status & Logs
status-web: ## Check WordPress app status
	cd web && flyctl status --app $(WEB_APP)

status-db: ## Check database app status
	cd db && flyctl status --app $(DB_APP)

logs-web: ## View WordPress app logs
	cd web && flyctl logs --app $(WEB_APP)

logs-db: ## View database app logs
	cd db && flyctl logs --app $(DB_APP)

# Configuration
secrets-web: ## Set WordPress secrets on Fly.io
	@echo "Setting WordPress secrets..."
	@echo "Database host will be: $(DB_APP).internal"
	@echo "WordPress URL will be: https://$(WEB_APP).fly.dev"
	cd web && flyctl secrets set \
		WORDPRESS_DB_HOST=$(DB_APP).internal \
		WORDPRESS_DB_USER=$(DB_USER) \
		WORDPRESS_DB_PASSWORD=$(DB_PASSWORD) \
		WORDPRESS_DB_NAME=$(DB_NAME) \
		WORDPRESS_CONFIG_EXTRA="define('WP_HOME', 'https://$(WEB_APP).fly.dev'); define('WP_SITEURL', 'https://$(WEB_APP).fly.dev');" \
		--app $(WEB_APP)
	@echo "WordPress secrets set!"

secrets-db: ## Set database secrets on Fly.io
	@echo "Setting database secrets..."
	cd db && flyctl secrets set \
		MYSQL_DATABASE=$(DB_NAME) \
		MYSQL_USER=$(DB_USER) \
		MYSQL_PASSWORD=$(DB_PASSWORD) \
		MYSQL_ROOT_PASSWORD=$(DB_ROOT_PASSWORD) \
		--app $(DB_APP)
	@echo "Database secrets set!"

# Initialize apps (first time setup)
init-web: ## Initialize WordPress app on Fly.io (first time only)
	@echo "Initializing WordPress app..."
	cd web && flyctl launch --no-deploy --name $(WEB_APP)
	@echo "WordPress app initialized. Update fly.toml with your app name, then run 'make deploy-web'"

init-db: ## Initialize database app on Fly.io (first time only)
	@echo "Initializing database app..."
	cd db && flyctl launch --no-deploy --name $(DB_APP)
	@echo "Database app initialized. Update fly.toml with your app name, then run 'make deploy-db'"

init-all: init-db init-web ## Initialize both apps on Fly.io (first time only)
	@echo ""
	@echo "Both apps initialized!"
	@echo "Next steps:"
	@echo "1. Update fly.toml files in web/ and db/ with your app names"
	@echo "2. Run 'make deploy-all' to deploy both apps"
	@echo "3. Run 'make secrets-web' to configure WordPress database connection"

