import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

File _getMigrationFile() {
  const paths = [
    'supabase/migrations/001_init.sql',
    '../supabase/migrations/001_init.sql',
    '../../supabase/migrations/001_init.sql',
  ];

  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) {
      return file;
    }
  }

  return File('supabase/migrations/001_init.sql');
}

void main() {
  group('Supabase Migration T25 - 001_init.sql', () {
    late String sqlContent;

    setUpAll(() {
      final file = _getMigrationFile();
      expect(file.existsSync(), isTrue,
          reason: 'File migrasi 001_init.sql harus tersedia.');
      sqlContent = file.readAsStringSync();
    });

    group('Struktur Tabel kos (ARCHITECTURE §3)', () {
      test('membuat tabel public.kos', () {
        expect(sqlContent, contains('CREATE TABLE public.kos'));
      });

      test('mendefinisikan primary key id uuid dengan default gen_random_uuid()', () {
        expect(
          RegExp(r'id\s+uuid\s+PRIMARY\s+KEY\s+DEFAULT\s+gen_random_uuid\(\)')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('mendefinisikan foreign key user_id ke auth.users(id) ON DELETE CASCADE', () {
        expect(
          RegExp(r'user_id\s+uuid\s+NOT\s+NULL\s+REFERENCES\s+auth\.users\(id\)\s+ON\s+DELETE\s+CASCADE')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('mendefinisikan field wajib nama, alamat, dan no_hp', () {
        expect(RegExp(r'nama\s+text\s+NOT\s+NULL').hasMatch(sqlContent), isTrue);
        expect(RegExp(r'alamat\s+text\s+NOT\s+NULL').hasMatch(sqlContent), isTrue);
        expect(RegExp(r'no_hp\s+text\s+NOT\s+NULL').hasMatch(sqlContent), isTrue);
      });

      test('mendefinisikan harga integer >= 0', () {
        expect(
          RegExp(r'harga\s+integer\s+NOT\s+NULL\s+CHECK\s*\(\s*harga\s*>=\s*0\s*\)')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test("mendefinisikan tipe dengan CHECK IN ('Putra', 'Putri', 'Campur')", () {
        expect(
          RegExp(r"tipe\s+text\s+NOT\s+NULL\s+CHECK\s*\(\s*tipe\s+IN\s*\(\s*'Putra'\s*,\s*'Putri'\s*,\s*'Campur'\s*\)\s*\)")
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('mendefinisikan 5 fasilitas boolean dengan default false', () {
        expect(RegExp(r'fasilitas_wifi\s+boolean.*DEFAULT\s+false').hasMatch(sqlContent), isTrue);
        expect(RegExp(r'fasilitas_ac\s+boolean.*DEFAULT\s+false').hasMatch(sqlContent), isTrue);
        expect(RegExp(r'fasilitas_kmd\s+boolean.*DEFAULT\s+false').hasMatch(sqlContent), isTrue);
        expect(RegExp(r'fasilitas_parkir\s+boolean.*DEFAULT\s+false').hasMatch(sqlContent), isTrue);
        expect(RegExp(r'fasilitas_kasur_lemari\s+boolean.*DEFAULT\s+false').hasMatch(sqlContent), isTrue);
      });

      test('mendefinisikan jumlah_kamar integer >= 0', () {
        expect(
          RegExp(r'jumlah_kamar\s+integer\s+NOT\s+NULL\s+CHECK\s*\(\s*jumlah_kamar\s*>=\s*0\s*\)')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('mendefinisikan deskripsi text dengan CHECK panjang <= 300', () {
        expect(
          RegExp(r'deskripsi\s+text\s+CHECK\s*\(\s*length\(deskripsi\)\s*<=\s*300\s*\)')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('mendefinisikan created_at dan updated_at timestamptz DEFAULT now()', () {
        expect(RegExp(r'created_at\s+timestamptz.*DEFAULT\s+now\(\)').hasMatch(sqlContent), isTrue);
        expect(RegExp(r'updated_at\s+timestamptz.*DEFAULT\s+now\(\)').hasMatch(sqlContent), isTrue);
      });
    });

    group('Index dan Optimasi (US01, US02)', () {
      test('membuat index lower(alamat) untuk pencarian area case-insensitive', () {
        expect(
          RegExp(r'CREATE\s+INDEX\s+idx_kos_alamat_lower\s+ON\s+public\.kos\s*\(\s*lower\(alamat\)\s*\)')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('membuat index created_at DESC untuk urut terbaru', () {
        expect(
          RegExp(r'CREATE\s+INDEX\s+idx_kos_created_at\s+ON\s+public\.kos\s*\(\s*created_at\s+DESC\s*\)')
              .hasMatch(sqlContent),
          isTrue,
        );
      });
    });

    group('Row Level Security (RLS) & Policies (US01-US04, US07, US08-AC2, US09-AC2)', () {
      test('mengaktifkan Row Level Security pada tabel kos', () {
        expect(
          RegExp(r'ALTER\s+TABLE\s+public\.kos\s+ENABLE\s+ROW\s+LEVEL\s+SECURITY;')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('kebijakan SELECT mengizinkan semua pengguna (anon & authenticated)', () {
        expect(
          RegExp(r'CREATE\s+POLICY\s+"kos_select_all"\s+ON\s+public\.kos\s+FOR\s+SELECT\s+USING\s*\(\s*true\s*\);')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('kebijakan INSERT hanya untuk pengguna terautentikasi dan user_id = auth.uid()', () {
        expect(
          RegExp(r'CREATE\s+POLICY\s+"kos_insert_owner"\s+ON\s+public\.kos\s+FOR\s+INSERT\s+TO\s+authenticated\s+WITH\s+CHECK\s*\(\s*auth\.uid\(\)\s*=\s*user_id\s*\);')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('kebijakan UPDATE hanya untuk pemilik kos (US08-AC2)', () {
        expect(
          RegExp(r'CREATE\s+POLICY\s+"kos_update_owner"\s+ON\s+public\.kos\s+FOR\s+UPDATE\s+TO\s+authenticated\s+USING\s*\(\s*auth\.uid\(\)\s*=\s*user_id\s*\)\s+WITH\s+CHECK\s*\(\s*auth\.uid\(\)\s*=\s*user_id\s*\);')
              .hasMatch(sqlContent),
          isTrue,
        );
      });

      test('kebijakan DELETE hanya untuk pemilik kos (US09-AC2)', () {
        expect(
          RegExp(r'CREATE\s+POLICY\s+"kos_delete_owner"\s+ON\s+public\.kos\s+FOR\s+DELETE\s+TO\s+authenticated\s+USING\s*\(\s*auth\.uid\(\)\s*=\s*user_id\s*\);')
              .hasMatch(sqlContent),
          isTrue,
        );
      });
    });

    group('Trigger updated_at', () {
      test('membuat fungsi trigger dan trigger auto-update updated_at', () {
        expect(sqlContent, contains('CREATE OR REPLACE FUNCTION public.set_updated_at()'));
        expect(sqlContent, contains('CREATE TRIGGER trg_kos_updated_at'));
        expect(sqlContent, contains('BEFORE UPDATE ON public.kos'));
      });
    });
  });
}
