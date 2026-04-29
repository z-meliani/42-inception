#!/bin/env bash

set -euo pipefail

# Ensure DOMAIN_NAME is set
: "${DOMAIN_NAME:?"variable is not set"}"

SSL_DIR="/etc/nginx/ssl"
mkdir -p "$SSL_DIR"

CRT_FILE="$SSL_DIR/$DOMAIN_NAME.crt"
KEY_FILE="$SSL_DIR/$DOMAIN_NAME.key"

# Use Docker secrets if they exist, otherwise generate self-signed certs
if [[ -f "/run/secrets/$DOMAIN_NAME.crt"
	&& -f "/run/secrets/$DOMAIN_NAME.key" ]]; then
	echo "Using SSL certificates from secrets..."
	ln -sf "/run/secrets/$DOMAIN_NAME.crt" "$CRT_FILE"
	ln -sf "/run/secrets/$DOMAIN_NAME.key" "$KEY_FILE"
else
	echo "Generating self-signed certificate..."
	openssl req -x509 -nodes -days 365 \
		-subj "/CN=$DOMAIN_NAME" \
		-newkey rsa:2048 \
		-keyout "$KEY_FILE" \
		-out "$CRT_FILE"
fi

# Expanding DOMAIN_NAME in wordpress.conf file
envsubst '$DOMAIN_NAME' < /etc/nginx/templates/wordpress.conf.template \
	> /etc/nginx/conf.d/wordpress.conf

# Starting Nginx
echo "CMD $@"
exec "$@"