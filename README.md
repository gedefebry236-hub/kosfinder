# KosFinder

KosFinder adalah aplikasi mobile pencarian dan pengelolaan informasi kos di area Singaraja berbasis **Flutter** dan **Supabase**. Aplikasi ini membantu pencari kos menemukan hunian berdasarkan area, harga, dan fasilitas tanpa perlu login, sekaligus memudahkan pemilik kos mempublikasikan dan memperbarui ketersediaan kamar secara mandiri.

- **Nama:** Gede Febri Andrian
- **NIM:** 2415051009
- **Versi:** 0.1.0

## Fitur Utama

### Pencari Kos (Tanpa Login)
- **Daftar Kos Terbaru:** Menampilkan seluruh kos yang tersedia secara berurutan dari yang paling baru, lengkap dengan nama, area/alamat, harga per bulan, tipe penghuni (`Putra`, `Putri`, `Campur`), serta label **Penuh** otomatis jika `jumlah_kamar = 0`.
- **Pencarian Area:** Mencari kos berdasarkan kata kunci area atau alamat secara *case-insensitive*.
- **Filter Harga & Fasilitas:** Menyaring kos berdasarkan batas harga maksimal dan fasilitas (`WiFi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor`, `Kasur & Lemari`) yang dapat dikombinasikan dengan pencarian area (logika `AND`).
- **Detail Kos:** Menampilkan informasi lengkap kos termasuk deskripsi, jumlah kamar tersedia, serta nomor HP/WhatsApp pemilik (hanya ditampilkan pada halaman detail).

### Pemilik Kos (Autentikasi Supabase)
- **Registrasi, Login, & Logout:** Autentikasi berbasis email dan password melalui Supabase Auth dengan *route guard* pada halaman pengelolaan.
- **Kelola Kos (CRUD):** Menambah, mengubah, dan menghapus data kos milik sendiri.
- **Update Cepat Ketersediaan Kamar:** Memperbarui jumlah kamar tersedia langsung dari halaman kelola kos.
- **Keamanan Data (RLS):** Hak akses baca/tulis ditegakkan melalui *Row Level Security* (RLS) di Supabase sehingga pemilik hanya dapat mengubah atau menghapus data miliknya sendiri.

## Cara Menjalankan

Aplikasi membutuhkan konfigurasi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` (publishable/anon key, **bukan** `service_role` key) melalui `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://contoh-project-anda.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh_anon_key_supabase_anda
```

Untuk build APK Android:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://contoh-project-anda.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh_anon_key_supabase_anda
```

## Batasan Versi 0.1.0

- Belum tersedia fitur pembayaran online, chat dalam aplikasi, ulasan/rating, maupun rekomendasi berbasis AI.
- Belum tersedia verifikasi identitas pemilik, unggah foto kos, dan integrasi peta/lokasi GPS.
- Belum tersedia fitur lupa password, peran admin, maupun *pagination* / *infinite scroll* pada daftar kos.
- Pengujian otomatis desktop Windows (`flutter_tester.exe`) terblokir kebijakan Application Control Windows 11, sehingga verifikasi rilis mengacu pada `flutter analyze` dan 28 *test case* pada `docs/test-plan.md` yang dijalankan pada perangkat Android SM A556E.
