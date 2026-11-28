# KosFinder — Daftar Task Pengembangan

> Setiap task = satu commit. Format commit: `task-<ID>: <deskripsi>`.
> Definition of Done: `flutter analyze` bersih, `flutter test` lulus, aplikasi jalan di device/emulator.

---

## Slice 1 — Daftar & Detail Kos

Hasil: pencari bisa melihat daftar kos dan detail kos. Aplikasi terhubung ke Supabase, ada halaman About.

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara menguji | Status |
|----|--------|-----------|------------------------|--------------|--------|
| T01 | Setup project Flutter, tambah package `supabase_flutter` dan `provider` | — | `pubspec.yaml` | `flutter pub get` berhasil | ⬜ |
| T02 | Konfigurasi Supabase via `--dart-define`, inisialisasi client di `main.dart` | ARCHITECTURE §4 | `lib/main.dart`, `lib/core/config.dart` | `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` → aplikasi jalan tanpa crash | ⬜ |
| T03 | Buat model `Kos` dari JSON Supabase | ARCHITECTURE §3 | `lib/models/kos.dart` | Unit test: `Kos.fromJson(map)` menghasilkan objek yang benar | ⬜ |
| T04 | Buat `KosRepository` — query semua kos urut terbaru | US01 | `lib/repositories/kos_repository.dart` | Unit test mock: repository mengembalikan `List<Kos>` urut `created_at` desc | ⬜ |
| T05 | Buat `KosListProvider` — state daftar kos (loading, data, error) | US01 | `lib/providers/kos_list_provider.dart` | Unit test: state berubah loading → data / error | ⬜ |
| T06 | Buat `KosListScreen` — tampilkan daftar kos (nama, area, harga, tipe, label "Penuh") | US01-AC1, AC2, AC3 | `lib/screens/kos_list_screen.dart`, `lib/widgets/kos_card.dart` | Widget test: list muncul; state kosong → "Belum ada kos tersedia"; error → pesan error + tombol coba lagi | ⬜ |
| T07 | Buat `KosDetailScreen` — tampilkan detail lengkap kos + no HP + label "Penuh" | US04-AC1, AC2 | `lib/screens/kos_detail_screen.dart` | Widget test: semua field tampil; kamar=0 → "Penuh" | ⬜ |
| T08 | Buat `AboutScreen` — tampilkan NIM & nama: **2415051009 — Gede Febri Andrian** | AGENTS.md §Informasi Mahasiswa | `lib/screens/about_screen.dart` | Widget test: teks "2415051009" dan "Gede Febri Andrian" ada di layar | ⬜ |
| T09 | Setup routing (`/`, `/detail`, `/about`) dan navigasi antar layar | ARCHITECTURE §2 | `lib/main.dart` | Jalankan di emulator: tap item → detail; menu About → about screen | ⬜ |

---

## Slice 2 — Pencarian & Filter

Hasil: pencari bisa mencari kos by area dan filter harga maks + fasilitas (kombinasi AND).

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara menguji | Status |
|----|--------|-----------|------------------------|--------------|--------|
| T10 | Tambah query pencarian area (case-insensitive `ilike`) di `KosRepository` | US02 | `lib/repositories/kos_repository.dart` | Unit test: query "singaraja" mengembalikan kos "Singaraja" | ⬜ |
| T11 | Tambah filter harga maks & fasilitas di `KosRepository` (logika AND) | US03 | `lib/repositories/kos_repository.dart` | Unit test: filter harga ≤ 800000 + WiFi → hanya kos yang sesuai | ⬜ |
| T12 | Update `KosListProvider` — terima parameter pencarian + filter | US02, US03 | `lib/providers/kos_list_provider.dart` | Unit test: panggil dengan keyword + filter → state berubah sesuai | ⬜ |
| T13 | Tambah search bar di `KosListScreen` + bottom sheet filter (harga maks, 5 checkbox fasilitas) | US02-AC1, AC2, US03-AC1, AC2, AC3 | `lib/screens/kos_list_screen.dart`, `lib/widgets/filter_bottom_sheet.dart` | Widget test: ketik area → list difilter; centang WiFi + set harga → list difilter; tidak ada hasil → "Kos tidak ditemukan" | ⬜ |

---

## Slice 3 — Login & Logout Pemilik

Hasil: pemilik bisa daftar, login, dan logout. Route guard aktif.

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara menguji | Status |
|----|--------|-----------|------------------------|--------------|--------|
| T14 | Buat `AuthRepository` — sign up, sign in, sign out, get current user | US05, US06, US10 | `lib/repositories/auth_repository.dart` | Unit test mock: sign in berhasil / gagal, sign out menghapus session | ⬜ |
| T15 | Buat `AuthProvider` — state auth (loading, authenticated, unauthenticated, error) | US05, US06, US10 | `lib/providers/auth_provider.dart` | Unit test: login → authenticated; logout → unauthenticated | ⬜ |
| T16 | Buat `LoginScreen` — form email + password, tombol login, link ke register | US06-AC1, AC2 | `lib/screens/login_screen.dart` | Widget test: submit valid → navigasi; password salah → pesan error | ⬜ |
| T17 | Buat `RegisterScreen` — form email + password, validasi min 6 karakter | US05-AC1, AC2 | `lib/screens/register_screen.dart` | Widget test: email baru → navigasi ke MyKos; email duplikat → pesan error | ⬜ |
| T18 | Setup route `/login`, `/register`, `/my-kos` + route guard (redirect ke login jika belum auth) | ARCHITECTURE §2, US10-AC2 | `lib/main.dart` | Test navigasi: akses `/my-kos` tanpa login → redirect ke `/login` | ⬜ |
| T19 | Buat `MyKosScreen` (placeholder daftar kos milik pemilik) + tombol logout | US10-AC1 | `lib/screens/my_kos_screen.dart` | Widget test: tap logout → kembali ke `/`; state → unauthenticated | ⬜ |

---

## Slice 4 — Tambah, Ubah, Hapus Kos Milik Sendiri

Hasil: pemilik bisa CRUD kos milik sendiri. RLS aktif.

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara menguji | Status |
|----|--------|-----------|------------------------|--------------|--------|
| T20 | Tambah method `getMyKos`, `insertKos`, `updateKos`, `deleteKos` di `KosRepository` | US07, US08, US09 | `lib/repositories/kos_repository.dart` | Unit test mock: insert mengembalikan kos baru; update/delete berhasil | ⬜ |
| T21 | Buat `MyKosProvider` — state daftar kos milik pemilik + operasi CRUD | US07, US08, US09 | `lib/providers/my_kos_provider.dart` | Unit test: add/edit/delete → state list berubah sesuai | ⬜ |
| T22 | Update `MyKosScreen` — tampilkan kos milik pemilik, tombol tambah, tombol hapus + dialog konfirmasi | US09-AC1 | `lib/screens/my_kos_screen.dart` | Widget test: list muncul; tap hapus → dialog → konfirmasi → item hilang | ⬜ |
| T23 | Buat `KosFormScreen` — form tambah/ubah kos (semua field, validasi inline, deskripsi maks 300 char) | US07-AC1, AC2, AC3, US08-AC1 | `lib/screens/kos_form_screen.dart` | Widget test: submit kosong → validasi per field; deskripsi >300 → error; submit valid → kos tersimpan | ⬜ |
| T24 | Setup route `/kos-form` (mode add/edit) + navigasi dari `MyKosScreen` | ARCHITECTURE §2 | `lib/main.dart`, `lib/screens/my_kos_screen.dart` | Test navigasi: tap "+" → form add; tap item → form edit dengan data terisi | ⬜ |
| T25 | Buat tabel `kos` + RLS policy di Supabase (SQL migration) | ARCHITECTURE §3, US08-AC2, US09-AC2 | `supabase/migrations/` | Jalankan SQL di Supabase; test RLS: user A tidak bisa update/delete kos user B | ⬜ |

---

## Slice 5 — (Bonus) Ketersediaan Kamar

Hasil: pemilik bisa update cepat jumlah kamar dari `MyKosScreen` tanpa buka form.

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara menguji | Status |
|----|--------|-----------|------------------------|--------------|--------|
| T26 | Tambah method `updateJumlahKamar` di `KosRepository` | PRD §3 bonus | `lib/repositories/kos_repository.dart` | Unit test mock: update jumlah kamar berhasil | ⬜ |
| T27 | Tambah UI update cepat jumlah kamar di `MyKosScreen` (tombol +/− atau dialog angka) | PRD §3 bonus | `lib/screens/my_kos_screen.dart`, `lib/providers/my_kos_provider.dart` | Widget test: tap +/− → jumlah kamar berubah; 0 → "Penuh" di list pencari | ⬜ |

---

## Ringkasan Progress

| Slice | Task | Selesai |
|-------|------|---------|
| 1 — Daftar & Detail Kos | T01–T09 | 0/9 |
| 2 — Pencarian & Filter | T10–T13 | 0/4 |
| 3 — Login & Logout | T14–T19 | 0/6 |
| 4 — CRUD Kos Pemilik | T20–T25 | 0/6 |
| 5 — (Bonus) Ketersediaan | T26–T27 | 0/2 |
| **Total** | **T01–T27** | **0/27** |
