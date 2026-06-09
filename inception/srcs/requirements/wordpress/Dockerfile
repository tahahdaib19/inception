FROM debian:bookworm

ARG WP_CLI_VERSION=2.11.0
ARG WORDPRESS_VERSION=7.0

RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
		ca-certificates \
		curl \
		mariadb-client \
		php8.2-cli \
		php8.2-curl \
		php8.2-fpm \
		php8.2-gd \
		php8.2-intl \
		php8.2-mbstring \
		php8.2-mysql \
		php8.2-xml \
		php8.2-zip \
		tar \
	&& curl -fsSL "https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar" -o /usr/local/bin/wp \
	&& curl -fsSL "https://wordpress.org/wordpress-${WORDPRESS_VERSION}.tar.gz" -o /tmp/wordpress.tar.gz \
	&& mkdir -p /usr/src \
	&& tar -xzf /tmp/wordpress.tar.gz -C /usr/src \
	&& rm -f /tmp/wordpress.tar.gz \
	&& chmod +x /usr/local/bin/wp \
	&& rm -rf /var/lib/apt/lists/*

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/entrypoint.sh /usr/local/bin/wordpress-entrypoint.sh

RUN chmod +x /usr/local/bin/wordpress-entrypoint.sh \
	&& mkdir -p /run/php /var/www/html \
	&& chown -R www-data:www-data /run/php /var/www/html

WORKDIR /var/www/html

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/wordpress-entrypoint.sh"]
CMD ["php-fpm8.2", "-F"]
