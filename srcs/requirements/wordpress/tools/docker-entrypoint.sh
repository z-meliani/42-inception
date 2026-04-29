#!/usr/bin/env bash

# WORKDIR /var/www/html/wordpress
cd /var/www/html/wordpress

set -euo pipefail

# Ensure DOMAIN_NAME is set
: "${DOMAIN_NAME:?"variable is not set"}"

# +----------------------------------------+
# |              INSTALLATION              |
# +----------------------------------------+

# Download WordPress if admin user does not exist
if ! gosu www-data wp is-installed > /dev/null 2>&1; then
	echo "Downloading WordPress..."
	gosu www-data wp core download --version=6.9
	echo "WordPress downloaded successfully"
else
	echo "WordPress already downloaded"
fi


# +----------------------------------------+
# |             CONFIGURATION              |
# +----------------------------------------+

# Ensure the destination directory exists
mkdir -p /var/www/html/wordpress/config

# Copy DB user secret into the WordPress config directory
cp "$DB_USER_FILE" "/var/www/html/wordpress/config/$(basename "$DB_USER_FILE")"

# Export the new path to the DB user secret
export DB_USER_FILE="/var/www/html/wordpress/config/$(basename "$DB_USER_FILE")"

# Set ownership of wordpress directory to www-data
chown -R www-data:www-data .

# Set permissions for the DB user secret
chmod 400 "$DB_USER_FILE"

# Ensure DB_USER_FILE is set and exists
: "${DB_USER_FILE:?"variable is not set"}"
[[ -f "$DB_USER_FILE" ]] || {
	echo "Error: DB_USER_FILE: '$DB_USER_FILE' file not found" >&2;
	exit 1;
}

# Load admin credentials
set -a
. <(grep -E '^(MYSQL_USER|MYSQL_PASSWORD)=' "$DB_USER_FILE" | sed 's/[[:space:]]*$//')
set +a

# Ensure db user credentials are set
: "${MYSQL_USER:?"variable is not set"}"
: "${MYSQL_PASSWORD:?"variable is not set"}"
: "${WORDPRESS_DB_NAME:?"variable is not set"}"
: "${WORDPRESS_DB_HOST:?"variable is not set"}"

# Unload db user credentials
unset MYSQL_USER MYSQL_PASSWORD

# Ensure that wp-config.php exists
[[ -f "wp-config.php" ]] || {
	echo "Error: 'wp-config.php' file not found" >&2;
	exit 1;
}

# Wait for Mariadb start up
echo "Waiting for MariaDB..."
until nc -z "$WORDPRESS_DB_HOST" 3306; do
	sleep 1
done
echo "MariaDB is ready, starting WordPress setup..."


# +----------------------------------------+
# |                 ADMIN                  |
# +----------------------------------------+

# Ensure WP_ADMIN_FILE is set and exists
: "${WP_ADMIN_FILE:?"variable is not set"}"
[[ -f "$WP_ADMIN_FILE" ]] || {
	echo "Error: WP_ADMIN_FILE: '$WP_ADMIN_FILE' file not found" >&2;
	exit 1;
}

# Load admin credentials
set -a
. "$WP_ADMIN_FILE"
set +a

# Ensure admin variables are set
: "${WP_ADMIN_USER:?"variable is not set"}"
: "${WP_ADMIN_PASSWORD:?"variable is not set"}"

# Install WordPress if admin user does not exist
if ! gosu www-data wp user get "$WP_ADMIN_USER" > /dev/null 2>&1; then
	echo "Installing WordPress..."
	(gosu www-data wp core install \
		--url="$DOMAIN_NAME" \
		--title="Docker is great" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_email="$WP_ADMIN_USER@$DOMAIN_NAME" \
		--skip-email \
		--prompt=admin_password <<< "$WP_ADMIN_PASSWORD"
	) > /dev/null
	echo "WordPress installed successfully"
else
	echo "User '$WP_ADMIN_USER' already exists"
fi

# Unload admin user credentials
unset WP_ADMIN_USER WP_ADMIN_PASSWORD


# +----------------------------------------+
# |                 USER                   |
# +----------------------------------------+

# Ensure WP_USER_FILE is set and exists
: "${WP_USER_FILE:?"variable is not set"}"
[[ -f "$WP_USER_FILE" ]] || {
	echo "Error: WP_ADMIN_FILE: '$WP_USER_FILE' file not found" >&2;
	exit 1;
}

# Load user credentials
set -a
. "$WP_USER_FILE"
set +a

# Ensure all required user variables are set
: "${WP_USER_LOGIN:?"variable is not set"}"
: "${WP_USER_PASS:?"variable is not set"}"

# Add a WordPress user if it does not exist
if ! gosu www-data wp user get "$WP_USER_LOGIN" > /dev/null 2>&1; then
	echo "Adding a WordPress user..."
	(gosu www-data wp user create "$WP_USER_LOGIN" \
		"$WP_USER_LOGIN@$DOMAIN_NAME" \
		--prompt=user_pass <<< "$WP_USER_PASS" \
	) > /dev/null
	echo "WordPress user added successfully"
else
	echo "User '$WP_USER_LOGIN' already exists"
fi

# Unload user credentials
unset WP_USER_LOGIN WP_USER_PASS

# +----------------------------------------+
# |              START PHP-FPM             |
# +----------------------------------------+

echo "CMD $@"
exec "$@"