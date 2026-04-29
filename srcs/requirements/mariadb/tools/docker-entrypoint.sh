#!/bin/bash

set -euo pipefail

DB_INIT="/var/lib/mysql/.db_init"

# +----------------------------------------+
# |       SKIP INITIALIZATION IF DONE      |
# +----------------------------------------+

if [[ -f "$DB_INIT" ]]; then
	echo "MariaDB already initialized, skipping database setup..."
	echo "$@"
	exec gosu mysql "$@"
fi


# +----------------------------------------+
# |                GLOBAL                  |
# +----------------------------------------+

# Ensure root password is set
: "${MYSQL_DATABASE:?"variable is not set"}"


# +----------------------------------------+
# |                 ROOT                   |
# +----------------------------------------+

# Ensure DB_ROOT_FILE is set and exists
: "${DB_ROOT_FILE:?"variable is not set"}"
[[ -f "$DB_ROOT_FILE" ]] || {
	echo "Error: DB_ROOT_FILE: '$DB_ROOT_FILE' file not found" >&2;
	exit 1;
}

# Load root environment variables
set -a
. "$DB_ROOT_FILE"
set +a

# Ensure root password is set
: "${MYSQL_ROOT_PASSWORD:?"variable is not set"}"


# +----------------------------------------+
# |                 USER                   |
# +----------------------------------------+

# Check if DB_USER_FILE is set and file exist
: "${DB_USER_FILE:?"variable is not set"}"
[[ -f "$DB_USER_FILE" ]] || {
	echo "Error: DB_USER_FILE: '$DB_USER_FILE' file not found" >&2;
	exit 1;
}

set -a
. "$DB_USER_FILE"
set +a

# Ensure all required user variables are set
: "${MYSQL_USER:?"variable is not set"}"
: "${MYSQL_PASSWORD:?"variable is not set"}"


# +----------------------------------------+
# |               MariaDB                  |
# +----------------------------------------+

# Initialize MariaDB data directory if it's not
if [ ! -d /var/lib/mysql/mysql ]; then
	echo "Initializing MariaDB data directory..."
	mariadb-install-db --user=mysql --basedir=/var/lib/mysql
fi

# Start temporary MariaDB server
echo "Starting temporary MariaDB server..."
gosu mysql mysqld --socket=/run/mysqld/mysqld.sock & pid="$!"

# Wait until the server is ready
echo "Waiting server to be ready..."
set +e
until mysqladmin --socket=/run/mysqld/mysqld.sock ping --silent; do
	if ! kill -0 "$pid" 2>/dev/null; then
		echo "ERROR: mysqld exited before becoming ready"
		exit 1
	fi
	sleep 1
done
set -e
echo "MariaDB server is ready"


# Configure root user
echo "Managing 'root' user connection..."
mysql -uroot --socket=/run/mysqld/mysqld.sock <<EOF
	DROP USER IF EXISTS 'root'@'%';

	CREATE USER IF NOT EXISTS 'root'@'localhost';
	ALTER USER 'root'@'localhost' IDENTIFIED
		BY '${MYSQL_ROOT_PASSWORD//\'/\'\\\'\'}';
	GRANT ALL PRIVILEGES ON *.* TO 'root'@'localhost' WITH GRANT OPTION;

	FLUSH PRIVILEGES;
EOF
echo "User 'root' managed successfully"


# Create wordpress database and user
echo "Creating database and user..."
mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --socket=/run/mysqld/mysqld.sock <<-EOF
	CREATE DATABASE IF NOT EXISTS \`$MYSQL_DATABASE\`;

	CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%'
		IDENTIFIED BY '${MYSQL_PASSWORD//\'/\'\\\'\'}';
	GRANT SELECT,INSERT,UPDATE,DELETE,CREATE,ALTER,DROP,INDEX,LOCK TABLES
		ON \`$MYSQL_DATABASE\`.* TO '$MYSQL_USER'@'%';

	FLUSH PRIVILEGES;
EOF
echo "Database and user created successfully"


# Stop temporary MariaDB server
echo "Stopping temporary MariaDB server..."
mysqladmin -uroot -p"$MYSQL_ROOT_PASSWORD" shutdown
wait "$pid"

# Mark initialization as complete
touch "$DB_INIT"


# +----------------------------------------+
# |              START MariaDB             |
# +----------------------------------------+

echo "CMD $@"
exec gosu mysql "$@"