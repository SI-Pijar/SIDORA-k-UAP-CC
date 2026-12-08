$ErrorActionPreference = "Stop"

if (-not (Test-Path ".env")) {
    Copy-Item ".env.docker.example" ".env"
}

Write-Host "[1/5] Building & starting Docker containers..."
docker compose up -d --build

Write-Host "[2/5] Installing Composer dependencies (if missing)..."
docker compose exec -T app sh -c "if [ ! -f vendor/autoload.php ]; then composer install --no-interaction --prefer-dist --optimize-autoloader; fi"

Write-Host "[3/5] Ensuring APP_KEY is set..."
$envContent = Get-Content ".env" -Raw
if ($envContent -match '(?m)^APP_KEY=\s*$') {
    docker compose exec -T app php artisan key:generate --force
}

Write-Host "[4/5] Running migrations & seeders..."
docker compose exec -T app php artisan migrate --seed --force

Write-Host "[5/5] Creating storage symlink & clearing caches..."
docker compose exec -T app php artisan storage:link
docker compose exec -T app php artisan optimize:clear

Write-Host "Setup complete. Access SIDORA-k at http://localhost:8080"
