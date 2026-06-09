SHELL := /bin/bash

COMPOSE_FILE := srcs/docker-compose.yml
ENV_FILE := srcs/.env
LOGIN := thdaib
DATA_DIR := /home/$(LOGIN)/data
MARIADB_DATA := $(DATA_DIR)/mariadb
WORDPRESS_DATA := $(DATA_DIR)/wordpress
SECRETS_DIR := secrets

.PHONY: all prepare dirs secrets build up down start stop restart ps logs clean fclean re \
	test test-mariadb test-wordpress test-nginx test-volumes test-network secrets-print reset-secrets

all: up

prepare: dirs secrets

dirs:
	@mkdir -p $(MARIADB_DATA) $(WORDPRESS_DATA)

secrets:
	@umask 077; \
	mkdir -p $(SECRETS_DIR); \
	[ -f $(SECRETS_DIR)/db_root_password.txt ] || openssl rand -hex 18 > $(SECRETS_DIR)/db_root_password.txt; \
	[ -f $(SECRETS_DIR)/db_password.txt ] || openssl rand -hex 18 > $(SECRETS_DIR)/db_password.txt; \
	[ -f $(SECRETS_DIR)/wp_admin_password.txt ] || openssl rand -hex 18 > $(SECRETS_DIR)/wp_admin_password.txt; \
	[ -f $(SECRETS_DIR)/wp_user_password.txt ] || openssl rand -hex 18 > $(SECRETS_DIR)/wp_user_password.txt

build: prepare
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) build

up: prepare
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d --build

down:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) down

start:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) start

stop:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) stop

restart: down up

ps:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) ps

logs:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) logs -f

clean:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) down --remove-orphans

fclean:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) down -v --rmi local --remove-orphans || true
	@[ ! -d $(MARIADB_DATA) ] || docker run --rm -v $(MARIADB_DATA):/data debian:bookworm sh -c 'find /data -mindepth 1 -maxdepth 1 -exec rm -rf {} +'
	@[ ! -d $(WORDPRESS_DATA) ] || docker run --rm -v $(WORDPRESS_DATA):/data debian:bookworm sh -c 'find /data -mindepth 1 -maxdepth 1 -exec rm -rf {} +'
	@rm -rf $(MARIADB_DATA) $(WORDPRESS_DATA) 2>/dev/null || true

re: fclean up

test: test-mariadb test-wordpress test-nginx test-volumes test-network

test-mariadb:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) exec -T mariadb sh -lc '\
		mariadb -u"$$MYSQL_USER" -p"$$(cat "$$MYSQL_PASSWORD_FILE")" "$$MYSQL_DATABASE" \
		-e "SELECT 1 AS mariadb_ok;"'

test-wordpress:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) exec -T wordpress sh -lc '\
		php-fpm8.2 -t && wp core is-installed --path=/var/www/html --allow-root && \
		wp user list --path=/var/www/html --allow-root --field=user_login'

test-nginx:
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) exec -T nginx nginx -t
	@set -a; . $(ENV_FILE); set +a; \
		curl -kfsSI --resolve "$$DOMAIN_NAME:443:127.0.0.1" "https://$$DOMAIN_NAME/" | sed -n '1,8p'

test-volumes:
	@docker volume inspect mariadb wordpress >/dev/null
	@test -d $(MARIADB_DATA)
	@test -d $(WORDPRESS_DATA)
	@echo "named volumes and host data directories are present"

test-network:
	@docker network inspect inception >/dev/null
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) exec -T wordpress getent hosts mariadb >/dev/null
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) exec -T nginx getent hosts wordpress >/dev/null
	@echo "inception network resolves service names"

secrets-print:
	@echo "Database user password: $$(cat $(SECRETS_DIR)/db_password.txt)"
	@echo "WordPress owner password: $$(cat $(SECRETS_DIR)/wp_admin_password.txt)"
	@echo "WordPress author password: $$(cat $(SECRETS_DIR)/wp_user_password.txt)"

reset-secrets:
	@rm -f $(SECRETS_DIR)/*.txt
	@$(MAKE) secrets
