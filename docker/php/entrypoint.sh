#!/bin/sh
set -e

cd /var/www

# 1. Siapkan folder runtime Laravel
mkdir -p \
    storage/app/public \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache

# 2. Pastikan PHP-FPM (user www-data) boleh menulis ke folder storage dan cache
chown -R www-data:www-data storage bootstrap/cache
chmod -R ug+rwX storage bootstrap/cache

# 3. Install dependensi Composer jika folder vendor belum ada
if [ ! -f vendor/autoload.php ]; then
    echo "[entrypoint] Menginstall dependensi Composer (pertama kali agak lama)..."
    composer install --no-interaction --prefer-dist --optimize-autoloader
fi

# 4. Buat file .env dari contoh jika belum ada
if [ ! -f .env ]; then
    echo "[entrypoint] Membuat .env dari .env.docker.example..."
    cp .env.docker.example .env
fi

# 5. Buat APP_KEY jika masih kosong
if grep -qE '^APP_KEY=[[:space:]]*$' .env; then
    echo "[entrypoint] Membuat APP_KEY..."
    php artisan key:generate --force
fi

# 6. Buat tabel dan isi akun demo (aman diulang karena seeder memakai insertOrIgnore)
echo "[entrypoint] Menjalankan migrasi dan seeder..."
php artisan migrate --seed --force || echo "[entrypoint] PERINGATAN: migrasi gagal, cek dengan: docker compose logs app"

# 7. Bersihkan cache konfigurasi lama
php artisan optimize:clear > /dev/null 2>&1 || true

echo "[entrypoint] Setup selesai. Buka http://localhost:8080"

exec "$@"
