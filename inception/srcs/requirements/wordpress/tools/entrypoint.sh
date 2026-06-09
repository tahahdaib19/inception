#!/bin/sh
set -eu

WP_PATH=/var/www/html

read_secret() {
	file="$1"
	if [ ! -f "$file" ]; then
		echo "missing secret file: $file" >&2
		exit 1
	fi
	tr -d '\r\n' < "$file"
}

: "${DOMAIN_NAME:?DOMAIN_NAME is required}"
: "${MYSQL_HOST:?MYSQL_HOST is required}"
: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
: "${MYSQL_PASSWORD_FILE:?MYSQL_PASSWORD_FILE is required}"
: "${WP_TITLE:?WP_TITLE is required}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is required}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL is required}"
: "${WP_ADMIN_PASSWORD_FILE:?WP_ADMIN_PASSWORD_FILE is required}"
: "${WP_USER:?WP_USER is required}"
: "${WP_USER_EMAIL:?WP_USER_EMAIL is required}"
: "${WP_USER_PASSWORD_FILE:?WP_USER_PASSWORD_FILE is required}"

MYSQL_PASSWORD="$(read_secret "$MYSQL_PASSWORD_FILE")"
WP_ADMIN_PASSWORD="$(read_secret "$WP_ADMIN_PASSWORD_FILE")"
WP_USER_PASSWORD="$(read_secret "$WP_USER_PASSWORD_FILE")"

mkdir -p /run/php "$WP_PATH"
chown -R www-data:www-data /run/php "$WP_PATH"

for _ in $(seq 1 60); do
	if mariadb-admin ping -h"$MYSQL_HOST" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent >/dev/null 2>&1; then
		break
	fi
	echo "Waiting for MariaDB at $MYSQL_HOST"
	sleep 2
done

if ! mariadb-admin ping -h"$MYSQL_HOST" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent >/dev/null 2>&1; then
	echo "MariaDB did not become ready" >&2
	exit 1
fi

if [ ! -f "$WP_PATH/wp-load.php" ]; then
	echo "Installing WordPress core files"
	cp -a /usr/src/wordpress/. "$WP_PATH"/
	chown -R www-data:www-data "$WP_PATH"
fi

if [ ! -f "$WP_PATH/wp-config.php" ]; then
	echo "Creating WordPress configuration"
	wp config create \
		--path="$WP_PATH" \
		--dbname="$MYSQL_DATABASE" \
		--dbuser="$MYSQL_USER" \
		--dbpass="$MYSQL_PASSWORD" \
		--dbhost="${MYSQL_HOST}:3306" \
		--skip-check \
		--allow-root
	chown www-data:www-data "$WP_PATH/wp-config.php"
fi

if ! wp core is-installed --path="$WP_PATH" --allow-root >/dev/null 2>&1; then
	echo "Installing WordPress site"
	wp core install \
		--path="$WP_PATH" \
		--url="https://${DOMAIN_NAME}" \
		--title="$WP_TITLE" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$WP_ADMIN_PASSWORD" \
		--admin_email="$WP_ADMIN_EMAIL" \
		--skip-email \
		--allow-root
else
	wp option update home "https://${DOMAIN_NAME}" --path="$WP_PATH" --allow-root >/dev/null
	wp option update siteurl "https://${DOMAIN_NAME}" --path="$WP_PATH" --allow-root >/dev/null
fi

if ! wp user get "$WP_USER" --path="$WP_PATH" --allow-root >/dev/null 2>&1; then
	wp user create "$WP_USER" "$WP_USER_EMAIL" \
		--path="$WP_PATH" \
		--user_pass="$WP_USER_PASSWORD" \
		--role=author \
		--allow-root
fi

chown -R www-data:www-data "$WP_PATH"

exec "$@"
