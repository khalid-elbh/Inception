#!/bin/bash
set -e

# Read secret passwords
DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(sed -n '1p' /run/secrets/credentials)
WP_USER_PASSWORD=$(sed -n '2p' /run/secrets/credentials)

cd /var/www/html

# Wait for MariaDB to become ready
echo "Waiting for MariaDB..."
while ! mariadb-admin ping -h"mariadb" -u"$MYSQL_USER" -p"$DB_PASSWORD" --silent; do
    sleep 2
done

if [ ! -f wp-config.php ]; then
    echo "Configuring WordPress..."
    
    wp core download --allow-root

    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost="mariadb" \
        --allow-root

    wp core install \
        --url="$DOMAIN_NAME" \
        --title="Inception" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --allow-root

    wp user create \
        "$WP_USER" "$WP_USER_EMAIL" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author \
        --allow-root

    chown -R www-data:www-data /var/www/html
fi


exec php-fpm8.2 -F


