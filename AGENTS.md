# AGENTS.md — Aturan Kerja Agen AI

## Konteks Proyek

KosFinder adalah aplikasi pencarian kos berbasis Flutter. Dokumen acuan:

- [`docs/PRD.md`](file:///d:/Folder%20Semester%205/pemrograman%20mobile/kosfinder/docs/PRD.md) — Product Requirements Document
- [`docs/ARCHITECTURE.md`](file:///d:/Folder%20Semester%205/pemrograman%20mobile/kosfinder/docs/ARCHITECTURE.md) — Arsitektur sistem
- [`docs/TASKS.md`](file:///d:/Folder%20Semester%205/pemrograman%20mobile/kosfinder/docs/TASKS.md) — Daftar task pengembangan

Baca dokumen-dokumen di atas sebelum memulai pekerjaan.

## Cara Kerja

1. **Satu task per permintaan** — jangan menggabungkan beberapa task sekaligus.
2. **Jangan mengubah file di luar scope task** yang sedang dikerjakan.
3. **Rencanakan dulu** sebelum melakukan perubahan besar; jelaskan rencana dan minta persetujuan.
4. **Pilih solusi paling sederhana** yang memenuhi kebutuhan.
5. **Jangan menambah package/dependency baru** tanpa persetujuan eksplisit dari saya.

## Teknologi

| Komponen       | Teknologi   |
| -------------- | ----------- |
| Framework      | Flutter     |
| State Mgmt    | Provider    |
| Backend / DB   | Supabase    |

## Keamanan

- **Tidak ada key atau password** yang di-hardcode di dalam kode sumber.
- **`service_role` key tidak pernah dipakai di aplikasi** — hanya gunakan `anon` key.
- **Row Level Security (RLS)** di Supabase harus selalu aktif; hak akses ditegakkan melalui RLS policy, bukan di sisi aplikasi.

## Git

- **Satu task = satu commit.**
- Format pesan commit: `task-<ID>: <deskripsi singkat>` (contoh: `task-003: implementasi halaman login`).

## Definition of Done

Sebuah task dianggap selesai jika:

- [ ] `flutter analyze` — tidak ada warning atau error.
- [ ] `flutter test` — semua test lulus.
- [ ] Aplikasi berhasil dijalankan di device/emulator.
- [ ] Laporkan secara eksplisit **apa yang belum diuji** (edge case, integrasi, dll.).

## Informasi Mahasiswa

Tampilkan informasi berikut di halaman **About** aplikasi:

> **2415051009 — Gede Febri Andrian**
