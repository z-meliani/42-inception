FROM debian:bookworm-slim

# Install nginx and gettext-base (for envsubst in docker entrypoint)
RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
	gettext-base \
	nginx \
	openssl \
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/*

# Copy main nginx configuration file
# COPY ./conf/nginx.conf /etc/nginx/nginx.conf

# Copy wordpress server configuration file
RUN mkdir -p /etc/nginx/templates
COPY ./conf/wordpress.conf.template /etc/nginx/templates/

# Copy and set docker entrypoint
COPY ./tools/docker-entrypoint.sh	/usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

# Exposer Nginx port
EXPOSE 443

# Run nginx server as www-data
CMD ["nginx", "-g", "daemon off;"]