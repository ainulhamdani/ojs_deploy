#!/bin/sh
set -eu

CONFIG_TARGET="${CAPROVER_OJS_CONFIG:-/var/www/files/config.inc.php}"
CONFIG_LINK="${PKP_CONF:-/var/www/html/config.inc.php}"
PRIVATE_DIR="${CAPROVER_OJS_PRIVATE_DIR:-/var/www/files}"
PUBLIC_DIR="${CAPROVER_OJS_PUBLIC_DIR:-/var/www/html/public}"
CACHE_DIR="${CAPROVER_OJS_CACHE_DIR:-/var/www/html/cache}"

set_ini_value() {
    key="$1"
    value="$2"
    escaped_value="$(printf '%s' "$value" | sed 's/[\/&]/\\&/g')"

    if grep -q "^${key}[[:space:]]*=" "$CONFIG_TARGET"; then
        sed -i "s/^${key}[[:space:]]*=.*/${key} = ${escaped_value}/" "$CONFIG_TARGET"
    fi
}

mkdir -p "$PRIVATE_DIR" "$PUBLIC_DIR" "$CACHE_DIR"

if [ ! -f "$CONFIG_TARGET" ]; then
    cp /var/www/html/config.TEMPLATE.inc.php "$CONFIG_TARGET"
fi

rm -f "$CONFIG_LINK"
ln -s "$CONFIG_TARGET" "$CONFIG_LINK"

if [ "$(id -u)" = "0" ]; then
    chown -R www-data:www-data "$PRIVATE_DIR" "$PUBLIC_DIR" "$CACHE_DIR"
    chown www-data:www-data "$CONFIG_TARGET" || true
    chown -h www-data:www-data "$CONFIG_LINK" || true
fi

if [ -n "${SERVERNAME:-}" ]; then
    set_ini_value base_url "\"https://${SERVERNAME}\""
    set_ini_value allowed_hosts "'[\"${SERVERNAME}\"]'"
fi

set_ini_value files_dir "$PRIVATE_DIR"
set_ini_value public_files_dir public
set_ini_value restful_urls On
set_ini_value trust_x_forwarded_for On
set_ini_value force_ssl "${CAPROVER_FORCE_SSL:-Off}"

exec /usr/local/bin/pkp-start
