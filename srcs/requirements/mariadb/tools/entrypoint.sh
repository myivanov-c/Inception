#!/bin/bash

echo "Starting MariaDB..."

MYSQL_PASSWORD=$(cat /run/secrets/db_password)
MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql

if [ ! -d "/var/lib/mysql/mysql" ]; then
        echo "MariaDB is NOT initialized"
	NEED_INIT=true
        mariadb-install-db --user=mysql --datadir=/var/lib/mysql
else
        echo "MariaDB is already initialized"
	NEED_INIT=false
fi


if [ "$NEED_INIT" = true ]; then

	echo "Starting temporary MariaDB server..."

	mysqld --user=mysql --skip-networking --socket=/tmp/mariadb-init.sock --pid-file=/tmp/mariadb-init.pid &

	echo "Waiting for MaridDB..."

	mariadb-admin --socket=/tmp/mariadb-init.sock --wait=30 ping

	echo "Configuring MaridDB..."

	mariadb --socket=/tmp/mariadb-init.sock <<EOF
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

	echo "Stopping temporary MariaDB server..."

	mariadb-admin --socket=/tmp/mariadb-init.sock shutdown
fi

echo "Starting MariaDB..."

exec mysqld --user=mysql
