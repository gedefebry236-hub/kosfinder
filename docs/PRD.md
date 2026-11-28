# KosFinder — Product Requirements Document (v1)

## 1. Masalah & Tujuan

**Masalah.** Informasi kos tersebar di media sosial, grup WhatsApp, dan dari mulut ke mulut. Pencari sulit membandingkan harga dan fasilitas. Pemilik kesulitan memperbarui ketersediaan kamar.

**Tujuan yang dapat diukur:**

| # | Tujuan | Indikator |
|---|--------|-----------|
| T1 | Pencari menemukan kos yang sesuai dengan cepat | Dari halaman utama ke detail kos ≤ 3 tap |
| T2 | Pemilik mempublikasikan kos baru dengan mudah | Kos baru terpublikasi ≤ 5 menit setelah login |
| T3 | Data kos terisolasi per pemilik | 100 % operasi tulis ditolak jika `user_id` tidak cocok (RLS) |

## 2. Pengguna

| Peran | Deskripsi | Autentikasi |
|-------|-----------|-------------|
| **Pencari** | Mahasiswa / masyarakat yang mencari kos di sekitar kampus | Tidak perlu login |
| **Pemilik Kos** | Pemilik yang ingin mempublikasikan dan mengelola data kosnya | Email + password (Supabase Auth) |

## 3. Scope Versi 1

**Masuk:**

- Pencari: lihat daftar kos (semua data, urut terbaru), cari berdasarkan area (teks bebas, case-insensitive), filter harga maks & fasilitas, lihat detail kos. Pencarian dan filter dapat dikombinasikan (logika AND).
- Pemilik: registrasi, login, logout, tambah / ubah / hapus kos milik sendiri.
- Data kos: nama, alamat/area, harga/bulan (Rupiah, integer), tipe penghuni (Putra / Putri / Campur), fasilitas (5 checkbox: WiFi, AC, Kamar Mandi Dalam, Parkir Motor, Kasur & Lemari), jumlah kamar tersedia (integer ≥ 0), no HP/WA pemilik, deskripsi singkat (maks 300 karakter).
- Ketersediaan: jumlah kamar = 0 → label "Penuh" otomatis di sisi pencari.
- Keamanan data: Row Level Security (RLS) di Supabase.

**TIDAK masuk:**

- Pembayaran online, chat, ulasan & rating, rekomendasi AI.
- Verifikasi identitas pemilik, upload foto, peta.
- Lupa password, peran admin, pagination / infinite scroll.
- Update cepat jumlah kamar (bonus; dikerjakan setelah CRUD utama selesai).

## 4. Non-Functional Requirements

| Kategori | Requirement | Cara Uji |
|----------|-------------|----------|
| **Keamanan** | Semua operasi tulis pada tabel kos dilindungi RLS; hanya pemilik yang bersangkutan yang diizinkan. | Panggil update/delete dengan user lain → respons 403 / baris tidak berubah. |
| **Keamanan** | Password di-hash oleh Supabase Auth (bcrypt). | Inspeksi kolom `encrypted_password` di tabel `auth.users`. |
| **Keandalan** | Aplikasi menampilkan pesan error yang jelas saat koneksi ke server gagal. | Matikan koneksi → pesan error tampil, bukan layar putih. |
| **Kemudahan Pakai** | Form tambah/ubah kos memiliki validasi inline; error muncul di dekat field yang salah. | Submit form dengan field kosong → pesan validasi muncul per field. |
| **Performa** | Daftar kos dimuat dalam ≤ 3 detik pada koneksi 4G. | Ukur waktu load dengan profiler Flutter pada koneksi 4G. |
| **Privasi** | No HP/WA pemilik hanya tampil di halaman detail, bukan di daftar. | Buka daftar kos → no HP tidak terlihat; buka detail → no HP terlihat. |
| **Privasi** | Tidak ada data pribadi pencari yang dikumpulkan. | Periksa tabel & request; tidak ada penyimpanan data pencari. |

## 5. User Stories & 6. Acceptance Criteria

### US01 — Melihat daftar kos
> Sebagai **pencari**, saya ingin **melihat daftar semua kos yang tersedia (urut terbaru)**, agar **saya tahu kos apa saja yang tersedia**.

| ID | Given | When | Then |
|----|-------|------|------|
| US01-AC1 | Terdapat ≥ 1 kos di database | Pencari membuka halaman utama | Daftar kos tampil urut terbaru, dengan nama, area, harga/bulan, tipe penghuni, dan label "Penuh" jika kamar = 0 |
| US01-AC2 | Tidak ada data kos di database | Pencari membuka halaman utama | Pesan "Belum ada kos tersedia" ditampilkan |
| US01-AC3 | Koneksi internet terputus | Pencari membuka halaman utama | Pesan error koneksi ditampilkan dengan opsi coba lagi |

### US02 — Mencari kos berdasarkan area
> Sebagai **pencari**, saya ingin **mencari kos berdasarkan nama area atau alamat**, agar **saya hanya melihat kos di lokasi yang saya inginkan**.

| ID | Given | When | Then |
|----|-------|------|------|
| US02-AC1 | Terdapat kos dengan area "Singaraja" | Pencari mengetik "singaraja" (huruf kecil) | Kos dengan area "Singaraja" muncul (case-insensitive) |
| US02-AC2 | Tidak ada kos yang cocok dengan kata kunci | Pencari mengetik area yang tidak ada | Pesan "Kos tidak ditemukan" ditampilkan |

### US03 — Menyaring kos berdasarkan harga dan fasilitas
> Sebagai **pencari**, saya ingin **menyaring kos berdasarkan harga maksimal dan fasilitas, serta menggabungkannya dengan pencarian area**, agar **saya menemukan kos sesuai lokasi, budget, dan kebutuhan sekaligus**.

| ID | Given | When | Then |
|----|-------|------|------|
| US03-AC1 | Terdapat kos dengan harga 500 ribu–1 juta dan fasilitas WiFi | Pencari mengatur filter harga maks 800 ribu dan centang WiFi | Hanya kos dengan harga ≤ 800 ribu **dan** memiliki WiFi yang tampil |
| US03-AC2 | Tidak ada kos yang memenuhi kombinasi filter | Pencari mengatur filter sangat ketat | Pesan "Kos tidak ditemukan" ditampilkan |
| US03-AC3 | Pencari mengetik area "Singaraja" dan centang WiFi + AC | Pencari menerapkan pencarian dan filter bersamaan | Hanya kos di area "Singaraja" yang memiliki WiFi **dan** AC yang tampil (logika AND) |

### US04 — Melihat detail kos
> Sebagai **pencari**, saya ingin **melihat detail lengkap sebuah kos**, agar **saya bisa memutuskan dan menghubungi pemilik**.

| ID | Given | When | Then |
|----|-------|------|------|
| US04-AC1 | Kos memiliki data lengkap | Pencari mengetuk item kos di daftar | Halaman detail tampil: nama, alamat, harga, tipe penghuni, fasilitas, jumlah kamar, no HP/WA, deskripsi |
| US04-AC2 | Jumlah kamar = 0 | Pencari membuka detail kos tersebut | Label "Penuh" tampil dengan jelas |

### US05 — Mendaftar akun pemilik
> Sebagai **calon pemilik**, saya ingin **mendaftar dengan email dan password**, agar **saya bisa mengelola data kos saya**.

| ID | Given | When | Then |
|----|-------|------|------|
| US05-AC1 | Email belum terdaftar | Pemilik mengisi email valid dan password ≥ 6 karakter lalu submit | Akun dibuat, pemilik diarahkan ke halaman kelola kos |
| US05-AC2 | Email sudah terdaftar | Pemilik mengisi email yang sama | Pesan error "Email sudah terdaftar" ditampilkan |

### US06 — Login pemilik
> Sebagai **pemilik**, saya ingin **masuk dengan email dan password**, agar **saya bisa mengakses data kos saya**.

| ID | Given | When | Then |
|----|-------|------|------|
| US06-AC1 | Email dan password benar | Pemilik submit form login | Login berhasil, diarahkan ke halaman kelola kos |
| US06-AC2 | Password salah | Pemilik submit form login | Pesan error "Email atau password salah" ditampilkan |

### US07 — Menambah kos baru
> Sebagai **pemilik**, saya ingin **menambahkan data kos baru**, agar **pencari dapat menemukan kos saya**.

| ID | Given | When | Then |
|----|-------|------|------|
| US07-AC1 | Pemilik sudah login | Pemilik mengisi semua field wajib dan submit | Kos baru tersimpan dan muncul di daftar kos pencari |
| US07-AC2 | Pemilik sudah login | Pemilik submit form dengan field wajib kosong | Validasi inline muncul di field yang belum diisi |
| US07-AC3 | Pemilik sudah login | Pemilik mengisi deskripsi lebih dari 300 karakter | Validasi mencegah submit dan menampilkan pesan batas 300 karakter |

### US08 — Mengubah data kos milik sendiri
> Sebagai **pemilik**, saya ingin **mengubah data kos milik saya**, agar **informasi kos tetap akurat**.

| ID | Given | When | Then |
|----|-------|------|------|
| US08-AC1 | Pemilik sudah login dan memiliki kos | Pemilik mengubah harga lalu submit | Data kos diperbarui dan perubahan terlihat di daftar pencari |
| US08-AC2 | Pemilik sudah login | Pemilik mencoba mengubah kos milik pemilik lain (via API/RLS) | Operasi ditolak; data kos tidak berubah |

### US09 — Menghapus kos milik sendiri
> Sebagai **pemilik**, saya ingin **menghapus data kos milik saya**, agar **kos yang sudah tidak tersedia tidak tampil lagi**.

| ID | Given | When | Then |
|----|-------|------|------|
| US09-AC1 | Pemilik sudah login dan memiliki kos | Pemilik menekan hapus dan mengonfirmasi | Kos dihapus dari database dan tidak tampil lagi di daftar pencari |
| US09-AC2 | Pemilik sudah login | Pemilik mencoba menghapus kos milik pemilik lain (via API/RLS) | Operasi ditolak; kos tidak terhapus |

### US10 — Logout pemilik
> Sebagai **pemilik**, saya ingin **keluar dari akun saya**, agar **akun saya aman saat tidak digunakan**.

| ID | Given | When | Then |
|----|-------|------|------|
| US10-AC1 | Pemilik sedang login | Pemilik menekan tombol logout | Sesi berakhir, pemilik diarahkan ke halaman utama pencari, dan akses ke halaman kelola kos memerlukan login ulang |
| US10-AC2 | Pemilik sudah logout | Pemilik mencoba membuka halaman kelola kos | Pemilik diarahkan ke halaman login |
