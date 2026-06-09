*This project has been created as part of the 42 curriculum by thdaib.*

## Description

Inception is a small Docker infrastructure built for the 42 system administration curriculum. The mandatory stack contains three custom-built services:

- `nginx`: the only public entrypoint, exposed on port `443` with TLSv1.2/TLSv1.3.
- `wordpress`: WordPress served by PHP-FPM only, without NGINX.
- `mariadb`: the WordPress database server only, without NGINX.

The services communicate through a dedicated Docker bridge network named `inception`. WordPress files and the MariaDB database persist in Docker named volumes whose host data lives under `/home/thdaib/data`.

## Project Description

Docker packages each service with its own filesystem, runtime dependencies, and startup command. This project builds each image from `debian:bookworm`, the previous Debian stable release, and avoids ready-made service images. Docker Compose defines the service graph, network, secrets, and volumes, while the Makefile is the single command interface used for validation.

Main design choices:

- Each service has its own Dockerfile and container.
- NGINX is the only service with a host port mapping, and only `443` is exposed.
- MariaDB and WordPress credentials are loaded from local Docker secret files.
- Startup scripts initialize data only when the persistent volume is empty.
- Daemons run in the foreground as PID 1; no placeholder keepalive command is used.

Virtual Machines vs Docker:

Virtual machines emulate a full machine with a guest operating system and a larger resource footprint. Docker containers share the host kernel and isolate processes, filesystems, and networks, which makes them lighter and faster to rebuild for service-oriented infrastructure.

Secrets vs Environment Variables:

Environment variables are convenient for non-sensitive settings such as domain names and usernames. Secrets are better for passwords because Docker mounts them as files at runtime and they can be kept out of the Git repository.

Docker Network vs Host Network:

A Docker bridge network gives containers private service-name DNS and isolates internal ports from the host. Host networking removes that isolation and is forbidden by the subject.

Docker Volumes vs Bind Mounts:

Docker named volumes are managed by Docker and survive container rebuilds. This project declares named volumes for MariaDB and WordPress and points their local-driver storage to `/home/thdaib/data`, matching the subject's required host location.

## Instructions

Build and start the stack:

```sh
make
```

Stop the stack:

```sh
make down
```

Run validation checks:

```sh
make test
```

Print local generated credentials:

```sh
make secrets-print
```

Access the site at:

```text
https://thdaib.42.fr
```

If the host file is not configured yet, test with:

```sh
curl -k --resolve thdaib.42.fr:443:127.0.0.1 https://thdaib.42.fr/
```

## Resources

- Docker documentation: https://docs.docker.com/
- Docker Compose file reference: https://docs.docker.com/reference/compose-file/
- Docker secrets in Compose: https://docs.docker.com/compose/how-tos/use-secrets/
- NGINX SSL module: https://nginx.org/en/docs/http/ngx_http_ssl_module.html
- MariaDB server documentation: https://mariadb.com/kb/en/documentation/
- WordPress CLI handbook: https://make.wordpress.org/cli/handbook/
- Debian releases: https://www.debian.org/releases/

AI was used to help scaffold repetitive Docker configuration, write documentation drafts, and propose validation commands. The generated work was reviewed against the subject and tested locally service by service.
