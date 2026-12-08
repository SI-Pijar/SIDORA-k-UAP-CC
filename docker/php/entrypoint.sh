#!/bin/sh
set -e

cd /var/www

# Pastikan seluruh direktori runtime Laravel tersedia
mkdir -p \
    storage/app/public \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache

# Pastikan izin tulis untuk PHP-FPM (www-data) pada bind mount
chown -R www-data:www-data storage bootstrap/cache
chmod -R ug+rwX storage bootstrap/cache

# Install dependensi Composer jika direktori vendor belum lengkap
if [ ! -f vendor/autoload.php ]; then
    composer install --no-interaction --prefer-dist --optimize-autoloader
fi

exec "$@"
