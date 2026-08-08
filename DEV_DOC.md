# DEV_DOC — Inception (kel-bahr)

## Purpose
Developer documentation describing how to set up the development environment from scratch, build and launch the project with Makefile and Docker Compose, and manage containers/volumes.

## Prerequisites
- VM with:
  - Docker (recent stable)
  - docker-compose (v1.27+ or Compose v2)
  - make
- Network: ensure the evaluation hostname `kel-bahr.42.fr` resolves to the VM IP (edit /etc/hosts for local testing or configure DNS).

## Repository layout (expected)
- Makefile
- secrets/
- srcs/
  - docker-compose.yml
  - .env
  - requirements/
    - nginx/
      - Dockerfile
      - conf/nginx.conf
      - conf/ssl/ (certs, key)
    - wordpress/
      - Dockerfile
      - php-fpm configuration
      - wordpress files (mounted to named volume)
    - mariadb/
      - Dockerfile
      - conf/

## Environment variables
- Primary file: srcs/.env
- Must include at a minimum:
  - DOMAIN_NAME=kel-bahr.42.fr
  - MYSQL_USER=
  - MYSQL_DATABASE=
  - (other non-secret variables needed by compose)
- Do NOT store passwords in srcs/.env if the repo is shared. Use `secrets/` files or Docker secrets instead.

Example .env (do not commit real secrets):
DOMAIN_NAME=kel-bahr.42.fr
MYSQL_USER=wp_user
MYSQL_DATABASE=wordpress

## Secrets management
- Place sensitive values into `secrets/` files (ignored by git) or configure Docker secrets.
- Example files:
  - secrets/db_root_password.txt
  - secrets/db_password.txt
  - secrets/wordpress_admin_credentials.txt
- Bind them into containers via docker-compose secret or via file mounts (for the DB init scripts).

## Build & run (developer steps)
1. Populate secrets/ (create the password files).
2. Edit `srcs/.env`.
3. From repo root:
   - make
   - OR directly:
     - docker-compose -f srcs/docker-compose.yml up --build -d
4. To see logs:
   - docker-compose -f srcs/docker-compose.yml logs -f
5. To stop:
   - docker-compose -f srcs/docker-compose.yml down
   - To remove volumes as well (destructive): docker-compose down --volumes

## Docker commands useful for debugging
- List containers: docker ps
- Exec into a container: docker exec -it <container_name> /bin/sh (or /bin/bash)
- Inspect container logs: docker logs <container_name>
- Inspect volume mapping (host path):
  - docker volume inspect <volume_name>
  - The subject requires volumes to be stored under /home/kel-bahr/data on the host — verify by inspecting the volume mountpoint.
- Rebuild a single service:
  - docker-compose -f srcs/docker-compose.yml build <service>
- Restart a single service:
  - docker-compose -f srcs/docker-compose.yml restart <service>

## WordPress & DB developer notes
- WordPress files should be persisted in a named volume (wordpress_files). The DB data in a separate named volume (wordpress_db).
- Use official WP file structure and ensure file permissions allow php-fpm to read/write.
- DB initialization: prefer safe SQL scripts in the mariadb image entrypoint folder (e.g., /docker-entrypoint-initdb.d/) that read credentials from secrets/env vars.

## Network & TLS
- Create a user-defined Docker bridge network in docker-compose and attach services to it (no host networking).
- NGINX should be configured to permit only TLS v1.2 and v1.3:
  - ssl_protocols TLSv1.2 TLSv1.3;
  - Ensure cipher list and HTTP->HTTPS redirect are in place.
- NGINX must be the only service exposing host TCP/443.

## Volumes and Host paths
- The two named volumes must map internally to WordPress and DB data, and Docker must place their data under /home/kel-bahr/data on the host. Confirm with:
  - docker volume inspect <volume_name>  (look for "Mountpoint")
- Do not use bind mounts for these persistent storages.

## Testing & verification
- Confirm WordPress is reachable via HTTPS.
- Confirm DB connection from the WordPress container:
  - docker exec -it <wordpress_container> php -r "try { \$db = new PDO('mysql:host=mariadb;dbname=wordpress;charset=utf8', getenv('MYSQL_USER'), getenv('MYSQL_PASSWORD')); echo 'OK'; } catch (Exception \$e) { echo 'ERR: '.\$e->getMessage(); }"
- Verify TLS versions:
  - openssl s_client -connect kel-bahr.42.fr:443 -tls1_2
  - openssl s_client -connect kel-bahr.42.fr:443 -tls1_3

## Where data is stored
- Host folder (subject requirement): /home/kel-bahr/data
  - /home/kel-bahr/data/wordpress_files -> named volume content for WordPress files
  - /home/kel-bahr/data/wordpress_db -> named volume content for MariaDB files
- Confirm paths by inspecting volumes as noted above.

## Additional notes for reviewers
- The Makefile should build images using docker-compose and bring up the stack. Example Makefile targets to include:
  - all: build up
  - build: docker-compose -f srcs/docker-compose.yml build
  - up: docker-compose -f srcs/docker-compose.yml up -d
  - down: docker-compose -f srcs/docker-compose.yml down
  - clean: docker-compose -f srcs/docker-compose.yml down --volumes --remove-orphans
- Do not embed any plaintext passwords inside Dockerfiles or committed files.

## Resources
- Docker Docs: https://docs.docker.com/
- NGINX docs: https://nginx.org/en/docs/
- WordPress docs: https://wordpress.org/documentation/
- KodeKloud labs (used for hands-on practice): https://kodekloud.com/
- Inception tutorial reference used: https://tuto.grademe.fr/inception/

AI usage: Developer docs above were drafted with assistance from ChatGPT; adapt commands and paths to reflect the actual files and structure in your repository.