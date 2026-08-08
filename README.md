*This project has been created as part of the 42 curriculum by kel-bahr.*

# Inception (42 project)

## Description
This project is a small Docker-based infrastructure implementing the "Inception" subject from the 42 curriculum. It provides a secure NGINX reverse-proxy (TLS v1.2/1.3 only) exposing a WordPress site served by php-fpm and persisting data in named Docker volumes. MariaDB is used as the database. All containers run in the same Docker network and restart on failure.

Main goals:
- Build all service images from custom Dockerfiles (Alpine or Debian base).
- Two named volumes (WordPress files + WordPress database) stored under /home/kel-bahr/data on the host.
- NGINX is the only public entrypoint on TCP/443 with TLS v1.2 or v1.3.
- Use environment variables (srcs/.env). Use Docker secrets for confidential data when possible.
- Respect the project constraints described in the subject.

## Contents
- srcs/                  — Dockerfiles and service configs
  - requirements/
    - nginx/
    - wordpress/
    - mariadb/
- secrets/               — local-only secret files (ignored by git)
- Makefile               — build and start orchestration
- srcs/.env              — environment variables (example)
- README.md, USER_DOC.md, DEV_DOC.md

## Instructions (quick start)
1. Ensure the VM has Docker and docker-compose installed.
2. Put secret files (DB passwords, credentials) into `secrets/` and ensure they are gitignored.
3. Edit `srcs/.env` with your domain and non-sensitive variables. Do NOT put passwords into git.
   - DOMAIN_NAME=kel-bahr.42.fr
   - MYSQL_USER=your_db_user
   - MYSQL_DATABASE=wordpress
   - (other variables used by your docker-compose)
4. From repository root:
   - Build and start the stack (Makefile expected to call docker-compose):
     - make
     - OR: docker-compose -f srcs/docker-compose.yml up --build -d
5. Access WordPress at: https://kel-bahr.42.fr 
6. Stop the stack:
   - docker-compose -f srcs/docker-compose.yml down
   - To remove containers and networks but keep volumes: add --volumes only when you want to remove volumes.

Important: The NGINX container must listen only on port 443. HTTP (80) may redirect to 443 at the NGINX level but must not be left as the only open port for external access.

## Project design choices (short)
- OS base: Debian/Alpine chosen for minimal surface and compatibility with required packages (php-fpm, mariadb, nginx).
- Two named volumes:
  - wordpress_files volume -> host: /home/kel-bahr/data/wordpress_files
  - wordpress_db volume -> host: /home/kel-bahr/data/wordpress_db
- Network: a user-defined Docker network for service isolation (bridge). Do not use host networking.

## Comparisons (concise)
- Virtual Machines vs Docker
  - VM: Full OS per instance, heavier, slower boot, stronger isolation.
  - Docker: Lightweight containers sharing kernel, faster startup, better resource efficiency for app deployment; suitable for services like WordPress/php-fpm + MariaDB in this subject.
- Secrets vs Environment Variables
  - Env vars: Simple, convenient, but visible to any process that can read the container environment and to image history if baked in.
  - Secrets: Safer for confidential data (Docker secrets / mounted files); should be used for DB passwords and other credentials.
- Docker Network vs Host Network
  - Docker network (bridge): Isolated, controlled inter-service connectivity; preferred for this project.
  - Host network: Bypasses container network isolation; forbidden here and risks port collisions and weaker isolation.
- Docker Volumes vs Bind Mounts
  - Volumes: Managed by Docker, recommended for persistent data and portability.
  - Bind mounts: Direct host paths; forbidden for persistent WordPress data in this subject. Named volumes must be used and they must map to /home/kel-bahr/data on the host.

## Resources & references
- Docker official docs: https://docs.docker.com/
- KodeKloud hands-on labs: https://kodekloud.com/
- Inception tutorial reference: https://tuto.grademe.fr/inception/
- NGINX TLS & hardening docs: https://nginx.org/en/docs/
- WordPress & php-fpm docs: https://wordpress.org/support/article/installing-wordpress/
- MariaDB docs: https://mariadb.org/documentation/

AI usage: These README files were drafted with assistance from ChatGPT to accelerate writing and to ensure required sections are present. Review all generated content and adapt configuration examples to your actual implementation and secrets. I (the student) validated and adjusted the final text.

## Notes & cautions
- Do NOT commit any passwords or secrets to git. Use `secrets/` and .gitignore appropriately.
- Do not use `latest` image tags.
- Do not run containers with hacky infinite loops in entrypoints (e.g., `tail -f`, `sleep infinity`) — processes must be proper foreground processes.