#!/bin/bash

echo "Starting WordPress container..."

MYSQL_PASSWORD=$(cat /run/secrets/db_password)

if [ ! -f "/var/www/html/wp-includes/version.php" ]; then
	echo "WordPress files not found in volume."
	echo "Copying WordPress files..."

	cp -a /usr/src/wordpress/. /var/www/html
else
	echo "WordPress files already exist."
fi

if [ ! -f "/var/www/html/wp-config.php" ]; then
	echo "Creating wp-config.php"

	cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php

	sed -i "s/database_name_here/${MYSQL_DATABASE}/" /var/www/html/wp-config.php
	sed -i "s/username_here/${MYSQL_USER}/" /var/www/html/wp-config.php
	sed -i "s/password_here/${MYSQL_PASSWORD}/" /var/www/html/wp-config.php
	sed -i "s/'DB_HOST', 'localhost'/'DB_HOST', 'mariadb:3306'/" /var/www/html/wp-config.php
else
	echo "wp-config.php already exists."
fi

chown -R www-data:www-data /var/www/html

exec php-fpm8.2 -F
