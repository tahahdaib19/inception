# Developer Documentation

## Prerequisites

Install Docker with the Compose plugin. This project is intended to run in a virtual machine, as required by the subject.

The root directory must contain:

- `Makefile`
- `README.md`
- `USER_DOC.md`
- `DEV_DOC.md`
- `srcs/docker-compose.yml`
- `srcs/.env`
- `srcs/requirements/*/Dockerfile`
- `secrets/`

## Environment Setup

The main non-secret configuration is in:

```text
srcs/.env
```

It defines the login, domain, database name, database user, WordPress title, and WordPress usernames.

Secrets are local files under:

```text
secrets/
```

Generate missing secrets:

```sh
make secrets
```

The secret files are ignored by git through `.gitignore`.

## Build and Launch

Build images and start the stack:

```sh
make up
```

Build without starting:

```sh
make build
```

Stop:

```sh
make down
```

Rebuild from a clean persistent state:

```sh
make re
```

## Containers

The mandatory containers are:

- `mariadb`
- `wordpress`
- `nginx`

Each image is built locally from `debian:bookworm` and tagged with an explicit project tag:

- `mariadb:inception`
- `wordpress:inception`
- `nginx:inception`

## Volumes and Persistence

The Compose file declares Docker named volumes:

- `mariadb`
- `wordpress`

Their host storage paths are:

```text
/home/thdaib/data/mariadb
/home/thdaib/data/wordpress
```

MariaDB initializes its database only when `/var/lib/mysql/mysql` is missing. WordPress downloads and installs the site only when the WordPress volume has no existing installation.

## Useful Commands

Run service checks:

```sh
make test-mariadb
make test-wordpress
make test-nginx
```

Inspect the network:

```sh
docker network inspect inception
```

Inspect volumes:

```sh
docker volume inspect mariadb wordpress
```

Open a shell in a container:

```sh
docker compose -f srcs/docker-compose.yml --env-file srcs/.env exec wordpress sh
```

View logs for one service:

```sh
docker compose -f srcs/docker-compose.yml --env-file srcs/.env logs mariadb
docker compose -f srcs/docker-compose.yml --env-file srcs/.env logs wordpress
docker compose -f srcs/docker-compose.yml --env-file srcs/.env logs nginx
```
