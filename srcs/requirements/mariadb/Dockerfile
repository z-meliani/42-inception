FROM debian:bookworm-slim

# Install MariaDB server and gosu (for safe privileges drop)
RUN apt-get update \
	&& apt-get -y --no-install-recommends install \
	mariadb-server \
	gosu \
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/*

# Create needed directories and set permissions
RUN mkdir -p /run/mysqld /var/lib/mysql \
	&& chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Copy and set docker entrypoint
COPY ./tools/docker-entrypoint.sh	/usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

# Expose MariaDB port
EXPOSE 3306

# Start MariaDB as mysql user
CMD ["mysqld", "--bind-address=0.0.0.0"]