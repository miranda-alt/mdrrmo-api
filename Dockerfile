
FROM php:8.3-apache

# Install PostgreSQL support
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    && docker-php-ext-install pdo_pgsql \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Copy API files
COPY api/ /var/www/html/api/

# Copy incident endpoints
COPY incidents/ /var/www/html/api/incidents/

# Copy database configuration
COPY src/ /var/www/src/

# Create main homepage
RUN printf '%s\n' \
    '<?php' \
    'header("Content-Type: application/json; charset=utf-8");' \
    'http_response_code(200);' \
    'echo json_encode(["success"=>true,"message"=>"MDRRMO API is running","status"=>"online"], JSON_PRETTY_PRINT);' \
    > /var/www/html/index.php

# Configure Apache access
RUN printf '%s\n' \
    '<Directory /var/www/html>' \
    '    Options -Indexes +FollowSymLinks' \
    '    AllowOverride All' \
    '    Require all granted' \
    '</Directory>' \
    > /etc/apache2/conf-available/api.conf \
    && a2enconf api

# Set permissions
RUN chown -R www-data:www-data /var/www/html /var/www/src \
    && chmod -R 755 /var/www/html /var/www/src

# Configure Render port
RUN printf '%s\n' \
    '#!/bin/sh' \
    'set -eu' \
    'PORT="${PORT:-10000}"' \
    'sed -ri "s/^Listen 80$/Listen ${PORT}/" /etc/apache2/ports.conf' \
    'sed -ri "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf' \
    'exec apache2-foreground' \
    > /usr/local/bin/render-entrypoint \
    && chmod +x /usr/local/bin/render-entrypoint

EXPOSE 10000

CMD ["/usr/local/bin/render-entrypoint"]
