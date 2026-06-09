# User Documentation

## Services

This stack provides a WordPress website backed by MariaDB and served through NGINX over HTTPS:

- Website: `https://thdaib.42.fr`
- WordPress admin panel: `https://thdaib.42.fr/wp-admin`
- Public entrypoint: NGINX on host port `443`
- Internal services: WordPress PHP-FPM on port `9000`, MariaDB on port `3306`

## Start and Stop

Start everything:

```sh
make
```

Stop containers without deleting data:

```sh
make down
```

Restart:

```sh
make restart
```

Delete containers, local images, Docker volumes, and persisted data:

```sh
make fclean
```

## Access

The expected domain is:

```text
thdaib.42.fr
```

For browser access, add this line to `/etc/hosts` on the host machine:

```text
127.0.0.1 thdaib.42.fr
```

Then open:

```text
https://thdaib.42.fr
```

The certificate is self-signed, so the browser may show a warning. This is expected for a local 42 project.

## Credentials

Credentials are generated locally by `make secrets` and stored in:

```text
secrets/
```

Print the WordPress and database user passwords:

```sh
make secrets-print
```

The WordPress owner username is:

```text
thdaib_owner
```

The regular WordPress user is:

```text
thdaib_writer
```

The owner username intentionally does not contain `admin`, `Admin`, `administrator`, or `Administrator`.

## Health Checks

Show running containers:

```sh
make ps
```

Run all project checks:

```sh
make test
```

Inspect logs:

```sh
make logs
```

