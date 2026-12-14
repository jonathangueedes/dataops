SHELL := /bin/bash
.DEFAULT_GOAL := help
.RECIPEPREFIX := >

.PHONY: help test lint yaml fmt up down

help: ## Show this help
> @grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

test: ## Validate the repository structure
> @bash scripts/check-structure.sh

lint: ## Run lightweight lint checks
> @bash scripts/lint.sh

yaml: ## Validate YAML files
> @python3 scripts/validate-yaml.py

fmt: ## Format files (placeholder)
> @echo "No formatter configured yet."

up: ## Start the default lab (not implemented)
> @echo "No runnable lab yet. Start with labs/01-aws-api/README.md."

down: ## Stop the default lab (not implemented)
> @echo "Nothing to stop yet."
