# CapRover wrapper for the official PKP OJS image.
#
# Change this tag only after confirming the target OJS version exists on
# https://hub.docker.com/r/pkpofficial/ojs/tags and matches your database.
ARG OJS_IMAGE=pkpofficial/ojs:3_5_0-4
FROM ${OJS_IMAGE}

USER root

ENV PKP_CONF=/var/www/html/config.inc.php \
    PKP_CLI_INSTALL=0 \
    CAPROVER_OJS_CONFIG=/var/www/files/config.inc.php \
    CAPROVER_OJS_PRIVATE_DIR=/var/www/files \
    CAPROVER_OJS_PUBLIC_DIR=/var/www/html/public \
    CAPROVER_OJS_CACHE_DIR=/var/www/html/cache \
    CAPROVER_FORCE_SSL=Off

COPY caprover-ojs-start.sh /usr/local/bin/caprover-ojs-start
COPY caprover-proxy.conf /etc/apache2/conf-enabled/caprover-proxy.conf

RUN chmod +x /usr/local/bin/caprover-ojs-start \
    && mkdir -p /var/www/files /var/www/html/public /var/www/html/cache \
    && chown -R www-data:www-data /var/www/files /var/www/html/public /var/www/html/cache

EXPOSE 80

CMD ["/usr/local/bin/caprover-ojs-start"]
