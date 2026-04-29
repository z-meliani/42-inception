FROM debian:bookworm-slim

# Add the packages.sury.org/php repository
RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
	lsb-release \
	ca-certificates \
	apt-transport-https \
	curl \
	gosu \
	netcat-openbsd \
	&& curl -sSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb \
	&& dpkg -i /tmp/debsuryorg-archive-keyring.deb \
	&& echo "deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ $(lsb_release -sc) main" \
	> /etc/apt/sources.list.d/php.list \
	&& apt-get update \
	&& apt-get install -y --no-install-recommends \
	php8.5-fpm \
	php8.5-mysql \
	php8.5-zip \
	&& rm -rf /var/lib/apt/lists/* /tmp/debsuryorg-archive-keyring.deb

# Copy php-fpm config file
COPY ./conf/www.conf /etc/php/8.5/fpm/pool.d/

# Download wp-cli for wordpress installation and configuration
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
	&& chmod +x wp-cli.phar \
	&& mv wp-cli.phar /usr/local/bin/wp \
	&& mkdir -p /var/www/html/wordpress \
	&& chown -R www-data:www-data /var/www/html/wordpress/

# Change working directory
WORKDIR /var/www/html/wordpress

# Copy wordpress config file in wordpress directory
COPY ./conf/wp-config.php .

# Copy and set docker entrypoint
COPY ./tools/docker-entrypoint.sh	/usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

# Expose PHP-FPM
EXPOSE 9000

# Start PHP-FPM
CMD ["php-fpm8.5", "-F"]
