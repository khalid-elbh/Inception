#!/bin/bash

set -e

DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld

if [ ! -d /var/lib/mysql/${DB_NAME} ]; then

    mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null

    mariadbd --user=mysql --skip-networking &
    TEMP_PID=$!

    until mariadb-admin ping --silent; do
        sleep 0.5
    done

    mariadb -u root -e "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;"
    mariadb -u root -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';"
    mariadb -u root -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';"
    mariadb -u root -e "FLUSH PRIVILEGES;"
    mariadb -u root -e "DELETE FROM mysql.user WHERE User='';"
    mariadb -u root -e "DROP DATABASE IF EXISTS test;"
    mariadb -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';"
    mariadb -u root -e "FLUSH PRIVILEGES;"
    mariadb-admin -u root -p"${DB_ROOT_PASSWORD}" shutdown
    wait $TEMP_PID 2>/dev/null || true
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql