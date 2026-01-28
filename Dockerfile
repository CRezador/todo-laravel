# syntax=docker/dockerfile:1
FROM php:8.4-cli-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    $PHPIZE_DEPS \
    git curl unzip zip \
    libzip-dev libicu-dev \
    libonig-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    libpng-dev libjpeg62-turbo-dev libfreetype6-dev libwebp-dev \
  && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
  && docker-php-ext-install -j"$(nproc)" \
    pdo_mysql \
    mbstring \
    intl \
    zip \
    gd \
    opcache \
    xml \
    curl \
    bcmath \
    pcntl

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
ENV COMPOSER_ALLOW_SUPERUSER=1 COMPOSER_HOME=/tmp

WORKDIR /var/www/html
COPY . .

RUN mkdir -p storage bootstrap/cache \
  && chown -R www-data:www-data /var/www/html \
  && chmod -R 775 storage bootstrap/cache

EXPOSE 8000
CMD ["sh", "-lc", "\
  if [ ! -f .env ]; then cp .env.example .env; fi && \
  composer install --no-interaction --prefer-dist && \
  if ! grep -q '^APP_KEY=base64:' .env; then php artisan key:generate --force; fi && \
  php artisan serve --host=0.0.0.0 --port=8000 \
"]
