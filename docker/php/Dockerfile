FROM php:8.3-fpm

# Install dependencies sistem yang dibutuhkan Laravel, GD, Zip, dan PostgreSQL/MySQL
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    libpq-dev \
    zip \
    unzip \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        pdo_pgsql \
        pgsql \
        pdo_mysql \
        mbstring \
        exif \
        pcntl \
        bcmath \
        gd \
        zip \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Salin konfigurasi PHP tambahan
COPY docker/php/php.ini /usr/local/etc/php/conf.d/99-sidora.ini

# Set direktori kerja
WORKDIR /var/www

# Salin skrip entrypoint dan pastikan line ending LF (aman dari host Windows)
COPY docker/php/entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
    && chmod +x /usr/local/bin/docker-entrypoint.sh

# Salin source code aplikasi untuk mendukung build standalone
COPY . /var/www

# Install dependensi PHP jika belum ada di context build
RUN if [ ! -f vendor/autoload.php ]; then \
        composer install --no-interaction --prefer-dist --optimize-autoloader; \
    fi

RUN mkdir -p storage/app/public \
        storage/framework/cache/data \
        storage/framework/sessions \
        storage/framework/views \
        storage/logs \
        bootstrap/cache \
    && chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["php-fpm"]
