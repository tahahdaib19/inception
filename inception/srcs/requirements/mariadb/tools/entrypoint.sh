#!/bin/sh
set -eu

read_secret() {
	file="$1"
	if [ ! -f "$file" ]; then
		echo "missing secret file: $file" >&2
		exit 1
	fi
	tr -d '\r\n' < "$file"
}

sql_escape() {
	printf "%s" "$1" | sed "s/'/''/g"
}

: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
: "${MYSQL_ROOT_PASSWORD_FILE:?MYSQL_ROOT_PASSWORD_FILE is required}"
: "${MYSQL_PASSWORD_FILE:?MYSQL_PASSWORD_FILE is required}"

MYSQL_ROOT_PASSWORD="$(read_secret "$MYSQL_ROOT_PASSWORD_FILE")"
MYSQL_PASSWORD="$(read_secret "$MYSQL_PASSWORD_FILE")"
MYSQL_ROOT_PASSWORD_SQL="$(sql_escape "$MYSQL_ROOT_PASSWORD")"
MYSQL_PASSWORD_SQL="$(sql_escape "$MYSQL_PASSWORD")"
MYSQL_USER_SQL="$(sql_escape "$MYSQL_USER")"

mkdir -p /run/mysqld /var/lib/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql

if [ ! -f /var/lib/mysql/.inception-ready ]; then
	if [ ! -d /var/lib/mysql/mysql ]; then
		echo "Initializing MariaDB data directory"
		mariadb-install-db --user=mysql --datadir=/var/lib/mysql --skip-test-db >/dev/null
	fi

	mariadbd --user=mysql --skip-networking --socket=/run/mysqld/mysqld.sock &
	pid="$!"

	for _ in $(seq 1 60); do
		if mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; then
			break
		fi
		sleep 1
	done

	if ! mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; then
		echo "MariaDB initialization server did not become ready" >&2
		kill "$pid" 2>/dev/null || true
		exit 1
	fi

	if mariadb --socket=/run/mysqld/mysqld.sock -uroot -e "SELECT 1" >/dev/null 2>&1; then
		root_login="-uroot"
	else
		root_login="-uroot -p${MYSQL_ROOT_PASSWORD}"
	fi

	mariadb --socket=/run/mysqld/mysqld.sock $root_login <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD_SQL}';
DELETE FROM mysql.user WHERE User='';
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER_SQL}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD_SQL}';
ALTER USER '${MYSQL_USER_SQL}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD_SQL}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER_SQL}'@'%';
FLUSH PRIVILEGES;
SQL

	mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot -p"$MYSQL_ROOT_PASSWORD" shutdown
	wait "$pid"
	touch /var/lib/mysql/.inception-ready
	chown mysql:mysql /var/lib/mysql/.inception-ready
	echo "MariaDB initialization complete"
fi

exec "$@"
