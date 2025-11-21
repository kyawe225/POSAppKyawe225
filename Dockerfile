# Dockerfile
# ----------------------------------------------------------------------------
# Base image: PHP 8.2 with Apache
# ----------------------------------------------------------------------------
FROM php:8.2-apache

# ----------------------------------------------------------------------------
# 1) System packages & build tools
# ----------------------------------------------------------------------------
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
       git \
       curl \
       zip \
       unzip \
       libpng-dev \
       libonig-dev \
       libxml2-dev \
       libzip-dev \
       default-mysql-client \
       build-essential \
       autoconf \
       pkg-config \
       libssl-dev \
  && rm -rf /var/lib/apt/lists/*

# ----------------------------------------------------------------------------
# 2) Enable Apache rewrite module
# ----------------------------------------------------------------------------
RUN a2enmod rewrite

# ----------------------------------------------------------------------------
# 3) PHP extensions
# ----------------------------------------------------------------------------
RUN docker-php-ext-install \
      pdo_mysql \
      mbstring \
      exif \
      pcntl \
      bcmath \
      gd \
      zip \
      sockets

# ----------------------------------------------------------------------------
# 4) Composer
# ----------------------------------------------------------------------------
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# ----------------------------------------------------------------------------
# 5) Install PHP dependencies (cached)
# ----------------------------------------------------------------------------
WORKDIR /var/www/html
COPY composer.json composer.lock ./
RUN composer install \
      --optimize-autoloader \
      --no-dev \
      --no-scripts

# ----------------------------------------------------------------------------
# 6) Copy application code
# ----------------------------------------------------------------------------
COPY . .



# ----------------------------------------------------------------------------
# 8) Prepare cache & storage
# ----------------------------------------------------------------------------
RUN mkdir -p \
      bootstrap/cache \
      storage/app \
      storage/framework/cache/data \
      storage/framework/sessions \
      storage/framework/views \
      storage/logs \
  && chown -R www-data:www-data /var/www/html \
  && chmod -R 755 bootstrap/cache storage

# ----------------------------------------------------------------------------
# 9) Final autoloader optimization
# ----------------------------------------------------------------------------
RUN composer install &&  composer dump-autoload --optimize


# ----------------------------------------------------------------------------
# 7) Environment file & key
# ----------------------------------------------------------------------------
RUN if [ ! -f .env ]; then \
      [ -f .env.example ] && cp .env.example .env || echo "APP_NAME=Laravel" > .env; \
    fi \
  && php artisan key:generate

# ----------------------------------------------------------------------------
# 10) Expose & run Apache
# ----------------------------------------------------------------------------
EXPOSE 80
CMD ["apache2-foreground"]
