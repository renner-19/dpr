FROM php:8.2-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    zip \
    unzip \
    default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-install \
    pdo_mysql \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    zip \
    opcache

# Enable Apache modules
RUN a2enmod rewrite headers

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www/html

# Install Drupal using Composer
RUN composer create-project drupal/recommended-project:^10 /tmp/drupal --no-interaction && \
    mv /tmp/drupal/* /var/www/html/ && \
    mv /tmp/drupal/.* /var/www/html/ 2>/dev/null || true && \
    rm -rf /tmp/drupal

# Install Drush
RUN composer require drush/drush

# Set proper permissions
RUN chown -R www-data:www-data /var/www/html && \
    mkdir -p /var/www/html/web/sites/default/files && \
    chmod -R 775 /var/www/html/web/sites/default/files

# Configure Apache DocumentRoot
ENV APACHE_DOCUMENT_ROOT=/var/www/html/web
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf && \
    sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Copy custom PHP configuration
COPY config/php.ini /usr/local/etc/php/conf.d/drupal.ini

# Add health check script
COPY scripts/healthcheck.sh /usr/local/bin/healthcheck.sh
RUN chmod +x /usr/local/bin/healthcheck.sh

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=60s --retries=3 \
    CMD /usr/local/bin/healthcheck.sh

CMD ["apache2-foreground"]
