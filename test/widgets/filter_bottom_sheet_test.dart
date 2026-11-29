import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/widgets/filter_bottom_sheet.dart';
import 'package:provider/provider.dart';

class _FakeKosRepository implements KosRepository {
  @override
  Future<List<Kos>> getAllKos() async => const [];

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
  }) async =>
      const [];

  @override
  Future<List<Kos>> getMyKos(String userId) async => const [];

  @override
  Future<Kos> insertKos({
    required String userId,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Kos> updateKos({
    required String id,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteKos(String id) async {}

  @override
  Future<Kos> updateJumlahKamar(String id, int jumlahKamar) async {
    throw UnimplementedError();
  }
}

void main() {
  group('FilterBottomSheet', () {
    testWidgets('menampilkan semua 5 checkbox fasilitas dan input harga maksimal',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FilterBottomSheet(),
          ),
        ),
      );

      expect(find.text('Filter Kos'), findsOneWidget);
      expect(find.text('Harga Maksimal (per bulan)'), findsOneWidget);
      expect(find.byKey(const Key('maxPriceField')), findsOneWidget);

      expect(find.text('WiFi'), findsOneWidget);
      expect(find.text('AC'), findsOneWidget);
      expect(find.text('Kamar Mandi Dalam'), findsOneWidget);
      expect(find.text('Parkir Motor'), findsOneWidget);
      expect(find.text('Kasur & Lemari'), findsOneWidget);

      expect(find.text('Reset'), findsOneWidget);
      expect(find.text('Terapkan'), findsOneWidget);
    });

    testWidgets('bisa toggle 5 checkbox fasilitas dan memanggil onApply',
        (tester) async {
      int? appliedMaxPrice;
      bool? appliedWifi;
      bool? appliedAc;
      bool? appliedKmd;
      bool? appliedParkir;
      bool? appliedKasurLemari;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterBottomSheet(
              onApply: ({
                maxPrice,
                wifi,
                ac,
                kmd,
                parkir,
                kasurLemari,
              }) {
                appliedMaxPrice = maxPrice;
                appliedWifi = wifi;
                appliedAc = ac;
                appliedKmd = kmd;
                appliedParkir = parkir;
                appliedKasurLemari = kasurLemari;
              },
            ),
          ),
        ),
      );

      // Isi harga maksimal
      await tester.enterText(find.byKey(const Key('maxPriceField')), '850000');

      // Centang semua checkbox
      await tester.tap(find.text('WiFi'));
      await tester.tap(find.text('AC'));
      await tester.tap(find.text('Kamar Mandi Dalam'));
      await tester.tap(find.text('Parkir Motor'));
      await tester.tap(find.text('Kasur & Lemari'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(appliedMaxPrice, 850000);
      expect(appliedWifi, isTrue);
      expect(appliedAc, isTrue);
      expect(appliedKmd, isTrue);
      expect(appliedParkir, isTrue);
      expect(appliedKasurLemari, isTrue);
    });

    testWidgets('tombol Reset memanggil callback onReset', (tester) async {
      var resetCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterBottomSheet(
              initialMaxPrice: 500000,
              initialWifi: true,
              onReset: () {
                resetCalled = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('500000'), findsOneWidget);

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(resetCalled, isTrue);
    });

    testWidgets('membaca nilai awal dari KosListProvider jika tersedia',
        (tester) async {
      final repository = _FakeKosRepository();
      final provider = KosListProvider(repository: repository);
      await provider.fetchKos(
        maxPrice: 750000,
        wifi: true,
        ac: false,
        kmd: true,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<KosListProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(
              body: FilterBottomSheet(),
            ),
          ),
        ),
      );

      expect(find.text('750000'), findsOneWidget);

      final wifiCheckbox = tester.widget<CheckboxListTile>(
          find.byKey(const Key('filterWifiCheckbox')));
      expect(wifiCheckbox.value, isTrue);

      final acCheckbox = tester.widget<CheckboxListTile>(
          find.byKey(const Key('filterAcCheckbox')));
      expect(acCheckbox.value, isFalse);

      final kmdCheckbox = tester.widget<CheckboxListTile>(
          find.byKey(const Key('filterKmdCheckbox')));
      expect(kmdCheckbox.value, isTrue);
    });
  });
}