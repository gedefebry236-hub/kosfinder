import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';

void main() {
  group('Kos.fromJson', () {
    test('memetakan semua field JSON Supabase dengan benar', () {
      final json = <String, dynamic>{
        'id': '11111111-1111-1111-1111-111111111111',
        'user_id': '22222222-2222-2222-2222-222222222222',
        'nama': 'Kos Melati',
        'alamat': 'Jl. Udayana No. 10, Singaraja',
        'harga': 750000,
        'tipe': 'Putri',
        'fasilitas_wifi': true,
        'fasilitas_ac': false,
        'fasilitas_kmd': true,
        'fasilitas_parkir': true,
        'fasilitas_kasur_lemari': false,
        'jumlah_kamar': 3,
        'no_hp': '081234567890',
        'deskripsi': 'Dekat kampus Undiksha',
        'created_at': '2026-11-28T05:00:00.000Z',
        'updated_at': '2026-11-28T06:00:00.000Z',
      };

      final kos = Kos.fromJson(json);

      expect(kos.id, '11111111-1111-1111-1111-111111111111');
      expect(kos.userId, '22222222-2222-2222-2222-222222222222');
      expect(kos.nama, 'Kos Melati');
      expect(kos.alamat, 'Jl. Udayana No. 10, Singaraja');
      expect(kos.harga, 750000);
      expect(kos.tipe, 'Putri');
      expect(kos.fasilitasWifi, isTrue);
      expect(kos.fasilitasAc, isFalse);
      expect(kos.fasilitasKmd, isTrue);
      expect(kos.fasilitasParkir, isTrue);
      expect(kos.fasilitasKasurLemari, isFalse);
      expect(kos.jumlahKamar, 3);
      expect(kos.noHp, '081234567890');
      expect(kos.deskripsi, 'Dekat kampus Undiksha');
      expect(kos.createdAt, DateTime.utc(2026, 11, 28, 5, 0, 0));
      expect(kos.updatedAt, DateTime.utc(2026, 11, 28, 6, 0, 0));
      expect(kos.isPenuh, isFalse);
    });

    test('menggunakan default false untuk fasilitas null dan null untuk deskripsi', () {
      final json = <String, dynamic>{
        'id': '11111111-1111-1111-1111-111111111111',
        'user_id': '22222222-2222-2222-2222-222222222222',
        'nama': 'Kos Mawar',
        'alamat': 'Singaraja',
        'harga': 500000,
        'tipe': 'Putra',
        'fasilitas_wifi': null,
        'fasilitas_ac': null,
        'fasilitas_kmd': null,
        'fasilitas_parkir': null,
        'fasilitas_kasur_lemari': null,
        'jumlah_kamar': 0,
        'no_hp': '081234567891',
        'deskripsi': null,
        'created_at': '2026-11-28T05:00:00.000Z',
        'updated_at': '2026-11-28T05:00:00.000Z',
      };

      final kos = Kos.fromJson(json);

      expect(kos.fasilitasWifi, isFalse);
      expect(kos.fasilitasAc, isFalse);
      expect(kos.fasilitasKmd, isFalse);
      expect(kos.fasilitasParkir, isFalse);
      expect(kos.fasilitasKasurLemari, isFalse);
      expect(kos.deskripsi, isNull);
      expect(kos.isPenuh, isTrue);
    });
  });

  group('Kos.toJson', () {
    test('menghasilkan map JSON snake_case yang sesuai untuk round-trip', () {
      final kos = Kos(
        id: '11111111-1111-1111-1111-111111111111',
        userId: '22222222-2222-2222-2222-222222222222',
        nama: 'Kos Anggrek',
        alamat: 'Banyuasri, Singaraja',
        harga: 900000,
        tipe: 'Campur',
        fasilitasWifi: true,
        fasilitasAc: true,
        fasilitasKmd: false,
        fasilitasParkir: true,
        fasilitasKasurLemari: true,
        jumlahKamar: 2,
        noHp: '089876543210',
        deskripsi: 'Bebas jam malam',
        createdAt: DateTime.utc(2026, 11, 28, 5, 0, 0),
        updatedAt: DateTime.utc(2026, 11, 28, 6, 0, 0),
      );

      final json = kos.toJson();
      final parsed = Kos.fromJson(json);

      expect(json['user_id'], '22222222-2222-2222-2222-222222222222');
      expect(json['fasilitas_wifi'], isTrue);
      expect(json['fasilitas_ac'], isTrue);
      expect(json['fasilitas_kmd'], isFalse);
      expect(json['fasilitas_parkir'], isTrue);
      expect(json['fasilitas_kasur_lemari'], isTrue);
      expect(json['jumlah_kamar'], 2);
      expect(json['no_hp'], '089876543210');
      expect(parsed.id, kos.id);
      expect(parsed.nama, kos.nama);
      expect(parsed.createdAt, kos.createdAt);
      expect(parsed.updatedAt, kos.updatedAt);
    });
  });
}
