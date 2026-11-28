import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/screens/kos_detail_screen.dart';

Kos _sampleKos({
  int jumlahKamar = 4,
  bool wifi = true,
  bool ac = false,
  bool kmd = true,
  bool parkir = true,
  bool kasurLemari = false,
  String? deskripsi = 'Dekat kampus, lingkungan tenang dan aman.',
}) {
  final now = DateTime.utc(2026, 11, 28, 10);
  return Kos(
    id: 'kos-1',
    userId: 'user-1',
    nama: 'Kos Mawar Indah',
    alamat: 'Jl. Udayana No. 12, Singaraja',
    harga: 850000,
    tipe: 'Putri',
    fasilitasWifi: wifi,
    fasilitasAc: ac,
    fasilitasKmd: kmd,
    fasilitasParkir: parkir,
    fasilitasKasurLemari: kasurLemari,
    jumlahKamar: jumlahKamar,
    noHp: '081234567890',
    deskripsi: deskripsi,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('KosDetailScreen', () {
    testWidgets('menampilkan semua field detail kos dengan lengkap (AC1)',
        (tester) async {
      final kos = _sampleKos();

      await tester.pumpWidget(
        MaterialApp(
          home: KosDetailScreen(kos: kos),
        ),
      );

      expect(find.text('Detail Kos'), findsOneWidget);
      expect(find.text('Kos Mawar Indah'), findsOneWidget);
      expect(find.text('Jl. Udayana No. 12, Singaraja'), findsOneWidget);
      expect(find.text('Rp 850.000 / bulan'), findsOneWidget);
      expect(find.text('Putri'), findsOneWidget);
      expect(find.text('4 kamar tersedia'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);
      expect(
        find.text('Dekat kampus, lingkungan tenang dan aman.'),
        findsOneWidget,
      );

      expect(find.text('WiFi'), findsOneWidget);
      expect(find.text('Kamar Mandi Dalam'), findsOneWidget);
      expect(find.text('Parkir Motor'), findsOneWidget);
      expect(find.text('AC'), findsNothing);
      expect(find.text('Kasur & Lemari'), findsNothing);
      expect(find.text('Penuh'), findsNothing);
    });

    testWidgets('menampilkan label "Penuh" saat jumlahKamar = 0 (AC2)',
        (tester) async {
      final kos = _sampleKos(
        jumlahKamar: 0,
        wifi: false,
        kmd: false,
        parkir: false,
        deskripsi: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: KosDetailScreen(kos: kos),
        ),
      );

      expect(find.text('Penuh'), findsOneWidget);
      expect(find.text('0 kamar tersedia (Penuh)'), findsOneWidget);
      expect(find.text('Tidak ada fasilitas tambahan'), findsOneWidget);
      expect(find.text('Tidak ada deskripsi'), findsOneWidget);
    });
  });
}
