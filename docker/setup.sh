#!/usr/bin/env bash
set -euo pipefail

if [ ! -f .env ]; then
  cp .env.docker.example .env
fi

echo "[1/5] Building & starting Docker containers..."
docker compose up -d --build

echo "[2/5] Installing Composer dependencies (if missing)..."
docker compose exec -T app sh -c 'if [ ! -f vendor/autoload.php ]; then composer install --no-interaction --prefer-dist --optimize-autoloader; fi'

echo "[3/5] Ensuring APP_KEY is set..."
if grep -q '^APP_KEY=$' .env; then
  docker compose exec -T app php artisan key:generate --force
fi

echo "[4/5] Running migrations & seeders..."
docker compose exec -T app php artisan migrate --seed --force

echo "[5/5] Creating storage symlink & clearing caches..."
docker compose exec -T app php artisan storage:link || true
docker compose exec -T app php artisan optimize:clear

echo "Setup complete. Access SIDORA-k at http://localhost:8080"
