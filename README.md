# SIDORA-k: Sistem Informasi Donor Darah (Docker)

Project UAP Praktikum Cloud Computing, Program Studi Sistem Informasi, Universitas Lampung.

SIDORA-k adalah aplikasi web pengelolaan donor darah yang menghubungkan Unit Transfusi Darah (PMI) dengan Rumah Sakit. Aplikasi ini dikemas dan dijalankan menggunakan **Docker** dengan arsitektur empat container.

## Anggota Kelompok

| No | Nama | NPM |
| --- | --- | --- |
| 1 | Irma Nurhayati | 2417052001 |
| 2 | Hilmy Ahmad Sahl | 2417052026 |
| 3 | Ketrin Pertiwi | 2457052006 |
| 4 | Demas Ravinagata | 2457052007 |
| 5 | Pijar Rizky Hentawan | 2417052023 |

## Teknologi

| Bagian | Teknologi |
| --- | --- |
| Bahasa & framework | PHP 8.3, Laravel 12 |
| Web server | Nginx (alpine) |
| Database | PostgreSQL 16 (alpine) |
| Cache | Redis 7 (alpine) |
| Container | Docker & Docker Compose |

## Arsitektur Container

```text
Browser (localhost:8080)
         │
         ▼
   sidora_nginx (nginx:alpine, port 8080 -> 80)
         │ FastCGI: 9000
         ▼
    sidora_app (PHP 8.3-FPM + Laravel, dibangun dari docker/php/Dockerfile)
      │        │
      ▼        ▼
  sidora_db  sidora_redis
(postgres:16-alpine) (redis:7-alpine)
   :5432      :6379
```

Keempat container berada di satu jaringan `sidora-network`. Data database disimpan di volume `sidora_pgdata`, jadi tidak hilang walaupun container dihapus.

## File Docker

| File | Fungsi |
| --- | --- |
| `docker-compose.yml` | Menjalankan 4 service: app, nginx, db, redis |
| `docker/php/Dockerfile` | Membangun image PHP 8.3-FPM + ekstensi + Composer |
| `docker/php/entrypoint.sh` | Setup otomatis saat container start (`.env`, `APP_KEY`, migrasi, seeder) |
| `docker/php/php.ini` | Pengaturan PHP (upload 20 MB, zona waktu `Asia/Jakarta`) |
| `docker/nginx/default.conf` | Konfigurasi Nginx, root ke folder `public` |
| `.dockerignore` | File yang tidak ikut dikirim saat build image |
| `.env.docker.example` | Contoh konfigurasi environment untuk Docker |

## Cara Menjalankan

### 1. Prasyarat
- Docker Desktop sudah terpasang dan statusnya **Engine running**.
- Port `8080` dan `5433` di laptop tidak sedang dipakai (matikan Laragon/XAMPP dulu).

### 2. Ambil source code

```bash
git clone https://github.com/SI-Pijar/SIDORA-k-UAP-CC.git
cd SIDORA-k-UAP-CC
```

Atau klik tombol **Code -> Download ZIP** di halaman repository ini, lalu extract.

### 3. Build image dan jalankan container

```bash
docker compose up -d --build
```

Perintah ini akan:
1. Membangun image aplikasi dari `docker/php/Dockerfile`.
2. Mengunduh image `nginx`, `postgres`, dan `redis`.
3. Menjalankan keempat container.
4. Secara otomatis membuat `.env`, `APP_KEY`, tabel database, dan akun demo.

Pertama kali bisa memakan waktu 5–15 menit. Pantau prosesnya dengan:

```bash
docker compose logs -f app
```

Tunggu sampai muncul tulisan `[entrypoint] Setup selesai`, lalu tekan `Ctrl + C` untuk keluar dari log.

### 4. Buka aplikasi
Buka browser ke **http://localhost:8080**

### 5. Akun demo
Password semua akun: `password`

| Role | Email |
| --- | --- |
| Admin | admin@sidora.com |
| Petugas | petugas1@sidora.com |
| Rumah Sakit | rsud@sidora.com |

## Perintah Berguna

| Tujuan | Perintah |
| --- | --- |
| Melihat status container | `docker compose ps` |
| Melihat log aplikasi | `docker compose logs -f app` |
| Menghentikan container | `docker compose stop` |
| Menjalankan lagi | `docker compose up -d` |
| Menghapus container (data tetap aman di volume) | `docker compose down` |
| Menghapus container + data database | `docker compose down -v` |
| Reset database ke data awal | `docker compose exec app php artisan migrate:fresh --seed --force` |

## Troubleshooting

- **`port is already allocated`**: port `8080` atau `5433` dipakai aplikasi lain. Matikan Laragon/XAMPP, atau ganti `"8080:80"` di `docker-compose.yml` menjadi `"8081:80"`.
- **Halaman error 500**: lihat penyebabnya dengan `docker compose logs app`.
- **Login gagal setelah ganti password database di `.env`**: hapus volume lama dengan `docker compose down -v`, lalu `docker compose up -d --build` lagi.
