# SIMPAN

Aplikasi web pencatatan tabungan siswa untuk sekolah dasar dan menengah di Indonesia. Gratis, open-source, dan siap pakai.

## Fitur

| Role | Kemampuan |
|------|-----------|
| **Admin** | Kelola kelas, guru, orang tua, dan siswa; lihat semua transaksi dan rekap |
| **Kepala Sekolah** | Lihat rekap tabungan seluruh sekolah dan ekspor laporan CSV |
| **Guru** | Catat setor/tarik tabungan siswa di kelas yang dipegang |
| **Orang Tua** | Pantau saldo dan riwayat transaksi anak via kode akses (tanpa akun) |

## Tech Stack

- **Frontend** — Nuxt 4 (SPA mode), Vue 3, Pinia, Tailwind CSS
- **Backend** — Supabase (PostgreSQL + Auth + RLS)
- **Deploy** — Vercel (frontend) + Supabase Cloud (database)

---

## Setup Lokal

### Prasyarat

- Node.js ≥ 18
- Akun [Supabase](https://supabase.com) (gratis)
- Akun [Vercel](https://vercel.com) (opsional, untuk deploy)

### 1. Clone & Install

```bash
git clone https://github.com/shodiqarifin/simpan.git
cd simpan
npm install
```

### 2. Buat Project Supabase

1. Buka [supabase.com/dashboard](https://supabase.com/dashboard) → **New project**
2. Pilih region terdekat (misal: Singapore)
3. Catat **Project URL** dan **Publishable API Key** (Settings → API)

### 3. Jalankan Migrations

Buka **SQL Editor** di Supabase dashboard, lalu jalankan file-file berikut secara berurutan:

```
supabase/migrations/20260101_init.sql
supabase/migrations/20260529_students_balance.sql
supabase/migrations/20260529_users_email.sql
supabase/migrations/20260530_reset_user_password.sql
supabase/migrations/20260530_manage_school_user.sql
```

Cara: buka file, copy isi seluruhnya, paste ke SQL Editor, klik **Run**.

### 4. Load Seed Data (Demo)

Setelah semua migrations berhasil, jalankan file seed untuk mengisi data demo:

```
supabase/seed.sql
```

Seed ini membuat 1 sekolah demo dengan 4 akun, 2 kelas, 8 siswa, dan beberapa transaksi contoh.

### 5. Konfigurasi Environment

Buat file `.env` dari contoh:

```bash
cp .env.example .env
```

Isi dengan kredensial Supabase project kamu:

```env
SUPABASE_URL=https://[project-ref].supabase.co
SUPABASE_KEY=sb_publishable_[kunci-publishable]
```

### 6. Jalankan Dev Server

```bash
npm run dev
```

Buka [http://localhost:3000](http://localhost:3000) dan login dengan akun demo di bawah.

---

## Akun Demo

Setelah seed dijalankan, kamu bisa login dengan akun-akun berikut:

| Role | Email | Password |
|------|-------|----------|
| Admin | `admin@simpan.demo` | `demo1234` |
| Kepala Sekolah | `kepsek@simpan.demo` | `demo1234` |
| Guru | `guru1@simpan.demo` | `demo1234` |
| Orang Tua | `ortu@simpan.demo` | `demo1234` |

**Kode akses siswa** (untuk halaman `/akses` tanpa login):

| Siswa | Kode |
|-------|------|
| Andi Pratama | `8HHTHH` |
| Bintang Ramadhan | `GGJ4LB` |
| Citra Dewi | `69NP6W` |

---

## Deploy ke Vercel

1. Push repo ke GitHub
2. Buka [vercel.com](https://vercel.com) → **Add New Project** → pilih repo
3. Tambahkan environment variables di Vercel dashboard:
   - `SUPABASE_URL`
   - `SUPABASE_KEY`
4. Klik **Deploy**

Nuxt akan otomatis terdeteksi sebagai framework. Tidak perlu konfigurasi tambahan.

---

## Struktur Project

```
simpan/
├── app/
│   ├── pages/
│   │   ├── admin/        # Halaman admin (kelas, guru, ortu, siswa, pengaturan)
│   │   ├── guru/         # Halaman guru (tabungan, transaksi)
│   │   ├── kepsek/       # Halaman kepala sekolah (rekap, laporan)
│   │   └── akses/        # Halaman publik cek saldo (tanpa login)
│   ├── stores/           # Pinia stores (auth, classes, students, transactions)
│   ├── components/       # UI components (UiBtn, UiCard, UiModal, dll)
│   └── layouts/          # App layout + auth layout
├── supabase/
│   ├── migrations/       # SQL migrations (jalankan berurutan)
│   └── seed.sql          # Data demo
└── .env.example
```

---

## Kontribusi

Pull request terbuka. Untuk perubahan besar, buka issue terlebih dahulu.

1. Fork repo
2. Buat branch baru: `git checkout -b fitur/nama-fitur`
3. Commit: `git commit -m "feat: tambah fitur X"`
4. Push & buka Pull Request

---

## Dukung Project Ini

Jika Simpan bermanfaat, kamu bisa traktir kopi buat developernya:

[![Trakteer](https://cdn.trakteer.id/images/embed/trbtn-red-1.png)](https://trakteer.id/shodiq_arifin)

## Lisensi

MIT
