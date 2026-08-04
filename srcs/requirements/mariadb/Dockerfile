FROM alpine:3.19

RUN apk update && \
    apk add --no-cache mariadb mariadb-client && \
    rm -rf /var/cache/apk/*

COPY conf/50-server.cnf /etc/my.cnf.d/50-server.cnf
COPY tools/mariadb.sh /usr/local/bin/mariadb.sh

RUN chmod +x /usr/local/bin/mariadb.sh

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/mariadb.sh"]# Create directories
mkdir -p secrets \
         srcs/requirements/{bonus,mariadb/{conf,tools},nginx/{conf,tools},tools,wordpress/{conf,tools}}

# Create top-level files
touch Makefile
touch srcs/docker-compose.yml
touch srcs/.env

# Create secret files
touch secrets/credentials.txt
touch secrets/db_password.txt
touch secrets/db_root_password.txt

# Create Docker-related files
touch srcs/requirements/mariadb/Dockerfile
touch srcs/requirements/mariadb/.dockerignore

touch srcs/requirements/nginx/Dockerfile
touch srcs/requirements/nginx/.dockerignore

touch srcs/requirements/wordpress/Dockerfile
touch srcs/requirements/wordpress/.dockerignore
