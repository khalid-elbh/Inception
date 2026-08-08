# USER_DOC — Inception (kel-bahr)

## Purpose
This document helps an end user or administrator understand what the stack provides, how to start/stop it, how to access the website and admin panel, how to find credentials, and how to check service health.

## Services provided
- NGINX (TLS v1.2/1.3) — public reverse-proxy on port 443.
- WordPress — php-fpm backend running in its container.
- MariaDB — database for WordPress.

## Start and stop the project
From repository root:
- Start (using Makefile if provided):
  - make
  - OR: docker-compose -f srcs/docker-compose.yml up --build -d
- Stop:
  - docker-compose -f srcs/docker-compose.yml down
- Restart:
  - docker-compose -f srcs/docker-compose.yml restart

Note: The Makefile in the repository is expected to wrap the compose commands. If you prefer direct control, use docker-compose as shown above.

## Accessing the website and admin panel
- Website: https://kel-bahr.42.fr
- WordPress admin: https://kel-bahr.42.fr/wp-admin

If you used a self-signed certificate for testing, your browser may show a warning; for evaluation follow the project's TLS requirements or provide valid certs.

## Credentials and where they are stored
- Environment variables: srcs/.env (non-secret variables such as DOMAIN_NAME).
- Secrets (passwords): stored in `secrets/` files or as Docker secrets (recommended). These files must be gitignored.
- Example secret files (not committed):
  - secrets/db_root_password.txt
  - secrets/db_password.txt
  - secrets/wordpress_admin_credentials.txt

During the setup, ensure the WordPress DB user and the WordPress admin user are created per subject rules (two DB users; admin username must not contain "admin" or "administrator").

## Typical user flows
- Install and start stack: follow Start and stop section.
- Visit site: open a browser to https://kel-bahr.42.fr.
- Log into WP Admin: use the administrator account you created during setup.
- Create content: add posts/pages via WP admin interface.

## Checking service health
Useful commands to run on the host VM:
- List running containers:
  - docker ps
- View logs:
  - docker-compose -f srcs/docker-compose.yml logs nginx
  - docker-compose -f srcs/docker-compose.yml logs wordpress
  - docker-compose -f srcs/docker-compose.yml logs mariadb
- Show container status:
  - docker-compose -f srcs/docker-compose.yml ps
- Inspect volumes:
  - docker volume ls
  - docker volume inspect <volume_name>
- Check NGINX TLS:
  - openssl s_client -connect kel-bahr.42.fr:443 -tls1_2
  - openssl s_client -connect kel-bahr.42.fr:443 -tls1_3

## How to find and manage credentials
- Look in `secrets/` directory for password files (these are local only and must be ignored by git).
- If Docker secrets were used, view secrets on the manager or in the compose stacks per Docker docs (note: docker swarm usage differs).
- To change DB password, update the secrets and restart the DB container after following safe DB migration procedures.

## Troubleshooting quick tips
- If the site does not load:
  - Verify containers are running (docker ps).
  - Check NGINX logs for TLS errors.
  - Verify domain mapping: ensure kel-bahr.42.fr resolves to the VM IP (edit /etc/hosts for local testing).
- If WordPress cannot connect to DB:
  - Check mariadb container logs.
  - Ensure environment variables and secrets match the credentials in WordPress wp-config.php.
- If data is lost:
  - Confirm named volumes still exist (`docker volume ls`) and are mapped to /home/kel-bahr/data on the host.
  - Do not remove volumes unless intentional.

## Notes about admin user naming rule
Your WordPress administrator username must not contain `admin`, `Admin`, `administrator`, or `Administrator` (or derivatives like `admin-123`). Choose a different username and keep its credentials in the `secrets/` area.