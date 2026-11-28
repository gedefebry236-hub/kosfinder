import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/about_screen.dart';
import 'package:kosfinder/screens/kos_detail_screen.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';

class _FakeKosRepository implements KosRepository {
  _FakeKosRepository(this.items);

  final List<Kos> items;

  @override
  Future<List<Kos>> getAllKos() async => items;

  @override
  Future<List<Kos>> searchKos({
    String? area,
    int? maxPrice,
    bool? wifi,
    bool? ac,
    bool? kmd,
    bool? parkir,
    bool? kasurLemari,
    bool? fasilitasWifi,
    bool? fasilitasAc,
    bool? fasilitasKmd,
    bool? fasilitasParkir,
    bool? fasilitasKasurLemari,
  }) =>
      getAllKos();
}

Kos _sampleKos() {
  final now = DateTime.utc(2026, 11, 28, 10);
  return Kos(
    id: 'kos-1',
    userId: 'user-1',
    nama: 'Kos Mawar',
    alamat: 'Singaraja',
    harga: 750000,
    tipe: 'Putri',
    fasilitasWifi: true,
    jumlahKamar: 2,
    noHp: '081234567890',
    deskripsi: 'Dekat kampus',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('KosFinderApp routing', () {
    testWidgets('rute awal "/" menampilkan KosListScreen dan tap item ke "/detail"',
        (tester) async {
      final kos = _sampleKos();
      final repository = _FakeKosRepository([kos]);

      await tester.pumpWidget(KosFinderApp(kosRepository: repository));
      await tester.pumpAndSettle();

      expect(find.byType(KosListScreen), findsOneWidget);
      expect(find.text('Kos Mawar'), findsOneWidget);

      await tester.tap(find.text('Kos Mawar'));
      await tester.pumpAndSettle();

      expect(find.byType(KosDetailScreen), findsOneWidget);
      expect(find.text('Detail Kos'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);
    });

    testWidgets('rute "/about" menampilkan AboutScreen', (tester) async {
      final repository = _FakeKosRepository(const []);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          initialRoute: '/about',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('Gede Febri Andrian'), findsOneWidget);
      expect(find.text('2415051009'), findsOneWidget);
    });

    testWidgets('rute "/detail" tanpa argumen Kos menampilkan pesan fallback',
        (tester) async {
      final repository = _FakeKosRepository(const []);

      await tester.pumpWidget(
        KosFinderApp(
          kosRepository: repository,
          initialRoute: '/detail',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Data kos tidak ditemukan.'), findsOneWidget);
    });
  });
}
