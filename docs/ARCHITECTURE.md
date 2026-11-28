# KosFinder — Arsitektur Sistem (v1)

## 1. Pola Komponen

Aplikasi mengikuti pola empat lapis:

```
Screen  →  Provider  →  Repository  →  Supabase
(UI)       (state)      (data logic)   (backend)
```

| Lapis | Tugas | Contoh |
|-------|-------|--------|
| **Screen** | Menampilkan UI dan menerima input pengguna | `KosListScreen`, `KosDetailScreen` |
| **Provider** | Menyimpan state dan memanggil Repository, lalu `notifyListeners()` | `KosListProvider`, `AuthProvider` |
| **Repository** | Memanggil Supabase Client (query, insert, update, delete) dan memetakan JSON → model Dart | `KosRepository`, `AuthRepository` |
| **Supabase** | Database PostgreSQL + Auth; keamanan ditegakkan RLS | — |

**Story terkait:** semua US01–US10 menggunakan pola ini.

## 2. Daftar Layar & Navigasi

```
KosListScreen (home, "/")
  ├─ tap item → KosDetailScreen ("/detail")          [US01, US04]
  ├─ ikon search/filter → bottom sheet filter         [US02, US03]
  └─ tombol Login → LoginScreen ("/login")            [US06]
                        └─ link Daftar → RegisterScreen ("/register")  [US05]

LoginScreen / RegisterScreen
  └─ sukses → MyKosScreen ("/my-kos")                 [US06, US05]

MyKosScreen (daftar kos milik pemilik)
  ├─ tombol + → KosFormScreen ("/kos-form", mode:add)   [US07]
  ├─ tap item → KosFormScreen ("/kos-form", mode:edit)   [US08]
  ├─ tombol hapus → dialog konfirmasi → hapus            [US09]
  ├─ tombol logout → kembali ke KosListScreen            [US10]
  └─ menu About → AboutScreen ("/about")
```

**Route guard:** `MyKosScreen` dan `KosFormScreen` memerlukan login; jika belum login, arahkan ke `LoginScreen`.

## 3. Rencana Database

### Tabel `kos`

| Kolom | Tipe | Keterangan |
|-------|------|------------|
| `id` | `uuid` PK, default `gen_random_uuid()` | |
| `user_id` | `uuid` NOT NULL, FK → `auth.users(id)` ON DELETE CASCADE | Pemilik kos |
| `nama` | `text` NOT NULL | Nama kos |
| `alamat` | `text` NOT NULL | Alamat / area (dicari case-insensitive) [US02] |
| `harga` | `integer` NOT NULL, CHECK ≥ 0 | Harga per bulan dalam Rupiah [US03] |
| `tipe` | `text` NOT NULL, CHECK IN ('Putra','Putri','Campur') | Tipe penghuni |
| `fasilitas_wifi` | `boolean` DEFAULT false | [US03] |
| `fasilitas_ac` | `boolean` DEFAULT false | [US03] |
| `fasilitas_kmd` | `boolean` DEFAULT false | Kamar Mandi Dalam |
| `fasilitas_parkir` | `boolean` DEFAULT false | Parkir Motor |
| `fasilitas_kasur_lemari` | `boolean` DEFAULT false | Kasur & Lemari |
| `jumlah_kamar` | `integer` NOT NULL, CHECK ≥ 0 | 0 → "Penuh" [US01, US04] |
| `no_hp` | `text` NOT NULL | No HP/WA pemilik (hanya tampil di detail) [US04] |
| `deskripsi` | `text`, CHECK length ≤ 300 | [US07] |
| `created_at` | `timestamptz` DEFAULT `now()` | Urut terbaru [US01] |
| `updated_at` | `timestamptz` DEFAULT `now()` | |

Hanya ada **satu tabel** (`kos`). Data user ditangani sepenuhnya oleh `auth.users` bawaan Supabase.

### Aturan Akses (RLS)

| Operasi | Siapa | Kondisi | Story |
|---------|-------|---------|-------|
| **SELECT** | Semua orang (anon + authenticated) | — | US01, US02, US03, US04 |
| **INSERT** | Authenticated | `auth.uid() = user_id` | US07 |
| **UPDATE** | Authenticated | `auth.uid() = user_id` | US08 |
| **DELETE** | Authenticated | `auth.uid() = user_id` | US09 |

## 4. Konfigurasi

URL dan anon key Supabase diinjeksi saat build melalui `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...
```

Dibaca di Dart:

```dart
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
```

**Tidak ada key yang ditulis langsung di kode.** [AGENTS.md — Keamanan]

## 5. Rilis

1. Build APK:
   ```bash
   flutter build apk --release \
     --dart-define=SUPABASE_URL=... \
     --dart-define=SUPABASE_ANON_KEY=...
   ```
2. Upload APK ke **GitHub Releases** dengan tag versi (contoh: `v1.0.0`).

## 6. Package yang Dibutuhkan

| Package | Alasan | Story |
|---------|--------|-------|
| `supabase_flutter` | Client Supabase (Auth + Database) | US01–US10 |
| `provider` | State management (ChangeNotifierProvider) | US01–US10 |
| `flutter_test` (dev) | Unit & widget test | Definition of Done |
