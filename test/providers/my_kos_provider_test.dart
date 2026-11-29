import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/my_kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeKosRepository implements KosRepository {
  Future<List<Kos>> Function()? onGetAllKos;
  Future<List<Kos>> Function({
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
  })? onSearchKos;

  Future<List<Kos>> Function(String userId)? onGetMyKos;
  Future<Kos> Function({
    required String userId,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi,
    bool fasilitasAc,
    bool fasilitasKmd,
    bool fasilitasParkir,
    bool fasilitasKasurLemari,
  })? onInsertKos;

  Future<Kos> Function({
    required String id,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool fasilitasWifi,
    bool fasilitasAc,
    bool fasilitasKmd,
    bool fasilitasParkir,
    bool fasilitasKasurLemari,
  })? onUpdateKos;

  Future<void> Function(String id)? onDeleteKos;
  Future<Kos> Function(String id, int jumlahKamar)? onUpdateJumlahKamar;

  @override
  Future<List<Kos>> getAllKos() {
    final handler = onGetAllKos;
    if (handler == null) return Future.value(const []);
    return handler();
  }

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
  }) {
    final handler = onSearchKos;
    if (handler == null) return Future.value(const []);
    return handler(
      area: area,
      maxPrice: maxPrice,
      wifi: wifi,
      ac: ac,
      kmd: kmd,
      parkir: parkir,
      kasurLemari: kasurLemari,
      fasilitasWifi: fasilitasWifi,
      fasilitasAc: fasilitasAc,
      fasilitasKmd: fasilitasKmd,
      fasilitasParkir: fasilitasParkir,
      fasilitasKasurLemari: fasilitasKasurLemari,
    );
  }

  @override
  Future<List<Kos>> getMyKos(String userId) {
    final handler = onGetMyKos;
    if (handler == null) return Future.value(const []);
    return handler(userId);
  }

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
  }) {
    final handler = onInsertKos;
    if (handler == null) throw UnimplementedError();
    return handler(
      userId: userId,
      nama: nama,
      alamat: alamat,
      harga: harga,
      tipe: tipe,
      jumlahKamar: jumlahKamar,
      noHp: noHp,
      deskripsi: deskripsi,
      fasilitasWifi: fasilitasWifi,
      fasilitasAc: fasilitasAc,
      fasilitasKmd: fasilitasKmd,
      fasilitasParkir: fasilitasParkir,
      fasilitasKasurLemari: fasilitasKasurLemari,
    );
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
  }) {
    final handler = onUpdateKos;
    if (handler == null) throw UnimplementedError();
    return handler(
      id: id,
      nama: nama,
      alamat: alamat,
      harga: harga,
      tipe: tipe,
      jumlahKamar: jumlahKamar,
      noHp: noHp,
      deskripsi: deskripsi,
      fasilitasWifi: fasilitasWifi,
      fasilitasAc: fasilitasAc,
      fasilitasKmd: fasilitasKmd,
      fasilitasParkir: fasilitasParkir,
      fasilitasKasurLemari: fasilitasKasurLemari,
    );
  }

  @override
  Future<void> deleteKos(String id) {
    final handler = onDeleteKos;
    if (handler == null) return Future.value();
    return handler(id);
  }

  @override
  Future<Kos> updateJumlahKamar(String id, int jumlahKamar) {
    final handler = onUpdateJumlahKamar;
    if (handler != null) return handler(id, jumlahKamar);
    throw UnimplementedError();
  }
}

Kos _createSampleKos({
  String id = 'kos-1',
  String userId = 'user-1',
  String nama = 'Kos Melati',
  String alamat = 'Singaraja',
  int harga = 600000,
  String tipe = 'Putri',
  int jumlahKamar = 3,
  String noHp = '081234567890',
  String? deskripsi = 'Kos bersih dan nyaman',
  bool fasilitasWifi = true,
  bool fasilitasAc = false,
  bool fasilitasKmd = true,
  bool fasilitasParkir = true,
  bool fasilitasKasurLemari = true,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return Kos(
    id: id,
    userId: userId,
    nama: nama,
    alamat: alamat,
    harga: harga,
    tipe: tipe,
    jumlahKamar: jumlahKamar,
    noHp: noHp,
    deskripsi: deskripsi,
    fasilitasWifi: fasilitasWifi,
    fasilitasAc: fasilitasAc,
    fasilitasKmd: fasilitasKmd,
    fasilitasParkir: fasilitasParkir,
    fasilitasKasurLemari: fasilitasKasurLemari,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

void main() {
  group('MyKosProvider - State Awal & Inisialisasi', () {
    test('state awal bersih dan kosong', () {
      final repo = _FakeKosRepository();
      final provider = MyKosProvider(repository: repo);

      expect(provider.items, isEmpty);
      expect(provider.kosList, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.hasError, isFalse);
      expect(provider.isEmpty, isTrue);
      expect(provider.isNotEmpty, isFalse);
      expect(provider.count, 0);
      expect(provider.userId, isNull);
    });

    test('inisialisasi dengan userId menetapkan userId yang sesuai', () {
      final repo = _FakeKosRepository();
      final provider = MyKosProvider(repository: repo, userId: 'owner-123');

      expect(provider.userId, 'owner-123');
    });

    test('setUserId memperbarui userId aktif', () {
      final repo = _FakeKosRepository();
      final provider = MyKosProvider(repository: repo);

      provider.setUserId('new-owner');
      expect(provider.userId, 'new-owner');
    });
  });

  group('MyKosProvider.fetchMyKos', () {
    test('berhasil memuat daftar kos milik user', () async {
      final repo = _FakeKosRepository();
      final sampleList = [
        _createSampleKos(id: 'kos-1', nama: 'Kos Melati'),
        _createSampleKos(id: 'kos-2', nama: 'Kos Mawar'),
      ];
      repo.onGetMyKos = (userId) async => sampleList;

      final provider = MyKosProvider(repository: repo);

      final notifyEvents = <bool>[];
      provider.addListener(() {
        notifyEvents.add(provider.isLoading);
      });

      await provider.fetchMyKos('user-1');

      expect(provider.items, hasLength(2));
      expect(provider.items[0].nama, 'Kos Melati');
      expect(provider.items[1].nama, 'Kos Mawar');
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.hasError, isFalse);
      expect(provider.isEmpty, isFalse);
      expect(provider.isNotEmpty, isTrue);
      expect(provider.count, 2);
      expect(provider.userId, 'user-1');

      // Memastikan transisi state loading: true -> false
      expect(notifyEvents, contains(true));
      expect(notifyEvents.last, isFalse);
    });

    test('menangani error saat repo getMyKos gagal', () async {
      final repo = _FakeKosRepository();
      repo.onGetMyKos = (userId) async {
        throw const PostgrestException(message: 'Database query timeout');
      };

      final provider = MyKosProvider(repository: repo);
      await provider.fetchMyKos('user-1');

      expect(provider.items, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, 'Database query timeout');
      expect(provider.hasError, isTrue);
    });

    test('menangani error jika userId belum ditentukan', () async {
      final repo = _FakeKosRepository();
      final provider = MyKosProvider(repository: repo);

      await provider.fetchMyKos();

      expect(provider.items, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, contains('User ID'));
    });

    test('getMyKos dan loadMyKos memanggil fetchMyKos dengan benar', () async {
      final repo = _FakeKosRepository();
      final sampleList = [_createSampleKos(id: 'kos-1')];
      repo.onGetMyKos = (userId) async => sampleList;

      final provider = MyKosProvider(repository: repo);
      await provider.getMyKos('user-1');
      expect(provider.count, 1);

      await provider.loadMyKos('user-1');
      expect(provider.count, 1);
    });

    test('refresh memuat ulang data dengan userId aktif', () async {
      final repo = _FakeKosRepository();
      var fetchCount = 0;
      repo.onGetMyKos = (userId) async {
        fetchCount++;
        return [_createSampleKos(id: 'kos-$fetchCount')];
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      await provider.refresh();

      expect(fetchCount, 1);
      expect(provider.items.first.id, 'kos-1');

      await provider.refresh();
      expect(fetchCount, 2);
      expect(provider.items.first.id, 'kos-2');
    });
  });

  group('MyKosProvider.insertKos & addKos (US07)', () {
    test('insertKos berhasil menambahkan kos ke awal daftar', () async {
      final repo = _FakeKosRepository();
      final existingKos = _createSampleKos(id: 'kos-existing', nama: 'Kos Lama');
      final newKos = _createSampleKos(
        id: 'kos-new',
        nama: 'Kos Baru',
        harga: 850000,
        jumlahKamar: 4,
      );

      repo.onInsertKos = ({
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
        return newKos;
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([existingKos]);

      expect(provider.count, 1);

      var notified = false;
      provider.addListener(() => notified = true);

      final result = await provider.insertKos(
        nama: 'Kos Baru',
        alamat: 'Singaraja',
        harga: 850000,
        tipe: 'Putri',
        jumlahKamar: 4,
        noHp: '081234567890',
        fasilitasWifi: true,
      );

      expect(result, isNotNull);
      expect(result!.id, 'kos-new');
      expect(provider.count, 2);
      // Item baru berada di posisi terdepan (index 0)
      expect(provider.items[0].id, 'kos-new');
      expect(provider.items[1].id, 'kos-existing');
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(notified, isTrue);
    });

    test('addKos alias berhasil menambahkan kos', () async {
      final repo = _FakeKosRepository();
      final newKos = _createSampleKos(id: 'kos-add', nama: 'Kos Add');

      repo.onInsertKos = ({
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
        return newKos;
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      final result = await provider.addKos(
        nama: 'Kos Add',
        alamat: 'Singaraja',
        harga: 500000,
        tipe: 'Campur',
        jumlahKamar: 2,
        noHp: '081234567890',
      );

      expect(result?.id, 'kos-add');
      expect(provider.count, 1);
    });

    test('insertKos gagal jika repository melempar exception', () async {
      final repo = _FakeKosRepository();
      repo.onInsertKos = ({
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
        throw const PostgrestException(message: 'Gagal insert ke Supabase');
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      final result = await provider.insertKos(
        nama: 'Kos Baru',
        alamat: 'Singaraja',
        harga: 700000,
        tipe: 'Putra',
        jumlahKamar: 1,
        noHp: '081234567890',
      );

      expect(result, isNull);
      expect(provider.items, isEmpty);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, 'Gagal insert ke Supabase');
    });

    test('insertKos gagal jika userId null', () async {
      final repo = _FakeKosRepository();
      final provider = MyKosProvider(repository: repo);

      final result = await provider.insertKos(
        nama: 'Kos Baru',
        alamat: 'Singaraja',
        harga: 700000,
        tipe: 'Putra',
        jumlahKamar: 1,
        noHp: '081234567890',
      );

      expect(result, isNull);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, contains('User ID'));
    });
  });

  group('MyKosProvider.updateKos & editKos (US08)', () {
    test('updateKos berhasil memperbarui item di dalam daftar', () async {
      final repo = _FakeKosRepository();
      final initialKos1 = _createSampleKos(id: 'kos-1', nama: 'Kos Awal', harga: 500000);
      final initialKos2 = _createSampleKos(id: 'kos-2', nama: 'Kos Lain', harga: 700000);

      final updatedKos1 = _createSampleKos(id: 'kos-1', nama: 'Kos Diperbarui', harga: 650000);

      repo.onUpdateKos = ({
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
        return updatedKos1;
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([initialKos1, initialKos2]);

      var notified = false;
      provider.addListener(() => notified = true);

      final result = await provider.updateKos(
        id: 'kos-1',
        nama: 'Kos Diperbarui',
        alamat: 'Singaraja',
        harga: 650000,
        tipe: 'Putri',
        jumlahKamar: 3,
        noHp: '081234567890',
      );

      expect(result, isNotNull);
      expect(result!.nama, 'Kos Diperbarui');
      expect(result.harga, 650000);

      // Verifikasi state provider terupdate
      expect(provider.items[0].nama, 'Kos Diperbarui');
      expect(provider.items[0].harga, 650000);
      expect(provider.items[1].nama, 'Kos Lain');
      expect(provider.count, 2);
      expect(notified, isTrue);
      expect(provider.errorMessage, isNull);
    });

    test('editKos alias berhasil memperbarui item', () async {
      final repo = _FakeKosRepository();
      final initialKos = _createSampleKos(id: 'kos-1', nama: 'Kos Asli');
      final updatedKos = _createSampleKos(id: 'kos-1', nama: 'Kos Diedit');

      repo.onUpdateKos = ({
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
        return updatedKos;
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([initialKos]);

      final result = await provider.editKos(
        id: 'kos-1',
        nama: 'Kos Diedit',
        alamat: 'Singaraja',
        harga: 600000,
        tipe: 'Putri',
        jumlahKamar: 3,
        noHp: '081234567890',
      );

      expect(result?.nama, 'Kos Diedit');
      expect(provider.items.first.nama, 'Kos Diedit');
    });

    test('updateKos gagal jika repository melempar exception', () async {
      final repo = _FakeKosRepository();
      final initialKos = _createSampleKos(id: 'kos-1', nama: 'Kos Tetap');

      repo.onUpdateKos = ({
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
        throw const PostgrestException(message: 'Akses ditolak RLS');
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([initialKos]);

      final result = await provider.updateKos(
        id: 'kos-1',
        nama: 'Kos Diperbarui',
        alamat: 'Singaraja',
        harga: 800000,
        tipe: 'Putra',
        jumlahKamar: 2,
        noHp: '081234567890',
      );

      expect(result, isNull);
      expect(provider.items.first.nama, 'Kos Tetap');
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, 'Akses ditolak RLS');
    });
  });

  group('MyKosProvider.deleteKos & removeKos (US09)', () {
    test('deleteKos berhasil menghapus item dari daftar', () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', nama: 'Kos 1');
      final kos2 = _createSampleKos(id: 'kos-2', nama: 'Kos 2');

      repo.onDeleteKos = (id) async {};

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1, kos2]);

      expect(provider.count, 2);

      var notified = false;
      provider.addListener(() => notified = true);

      final success = await provider.deleteKos('kos-1');

      expect(success, isTrue);
      expect(provider.count, 1);
      expect(provider.items.first.id, 'kos-2');
      expect(notified, isTrue);
      expect(provider.errorMessage, isNull);
    });

    test('removeKos alias berhasil menghapus item', () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1');

      repo.onDeleteKos = (id) async {};

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final success = await provider.removeKos('kos-1');

      expect(success, isTrue);
      expect(provider.count, 0);
      expect(provider.isEmpty, isTrue);
    });

    test('deleteKos gagal jika repository melempar exception', () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1');

      repo.onDeleteKos = (id) async {
        throw const PostgrestException(message: 'Gagal menghapus data');
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final success = await provider.deleteKos('kos-1');

      expect(success, isFalse);
      expect(provider.count, 1);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, 'Gagal menghapus data');
    });
  });

  group('MyKosProvider - Helper & Utility', () {
    test('findById mengembalikan kos yang cocok atau null jika tidak ada', () {
      final repo = _FakeKosRepository();
      final provider = MyKosProvider(repository: repo);
      final kos = _createSampleKos(id: 'kos-99', nama: 'Kos Khusus');
      provider.setItems([kos]);

      expect(provider.findById('kos-99')?.nama, 'Kos Khusus');
      expect(provider.findById('non-existent'), isNull);
    });

    test('clearError membersihkan pesan error dan memicu listener', () {
      final repo = _FakeKosRepository();
      final provider = MyKosProvider(repository: repo);

      // Trigger error
      provider.fetchMyKos();
      expect(provider.hasError, isTrue);

      var notified = false;
      provider.addListener(() => notified = true);

      provider.clearError();
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(notified, isTrue);
    });
  });

  group('MyKosProvider - Update Cepat Jumlah Kamar [T27, PRD §3 bonus]', () {
    test('updateJumlahKamar berhasil memperbarui kamar dan state items',
        () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 3);
      final kos2 = _createSampleKos(id: 'kos-2', jumlahKamar: 1);

      repo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createSampleKos(id: id, jumlahKamar: jumlahKamar);
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1, kos2]);

      var notified = false;
      provider.addListener(() => notified = true);

      final result = await provider.updateJumlahKamar('kos-1', 5);

      expect(result, isNotNull);
      expect(result!.jumlahKamar, 5);
      expect(result.isPenuh, isFalse);
      expect(provider.items.first.jumlahKamar, 5);
      expect(provider.items.first.isPenuh, isFalse);
      expect(provider.items[1].jumlahKamar, 1);
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(notified, isTrue);
    });

    test('updateJumlahKamar dengan 0 menghasilkan kos dengan isPenuh true',
        () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 2);

      repo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createSampleKos(id: id, jumlahKamar: jumlahKamar);
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final result = await provider.updateJumlahKamar('kos-1', 0);

      expect(result, isNotNull);
      expect(result!.jumlahKamar, 0);
      expect(result.isPenuh, isTrue);
      expect(provider.items.first.jumlahKamar, 0);
      expect(provider.items.first.isPenuh, isTrue);
    });

    test('updateJumlahKamar gagal jika jumlahKamar negatif (< 0)', () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 2);

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final result = await provider.updateJumlahKamar('kos-1', -1);

      expect(result, isNull);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, 'Jumlah kamar tidak boleh kurang dari 0.');
      expect(provider.items.first.jumlahKamar, 2);
    });

    test(
        'updateJumlahKamar gagal saat repository melempar PostgrestException',
        () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 2);

      repo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        throw const PostgrestException(
            message: 'Gagal update kamar di database');
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final result = await provider.updateJumlahKamar('kos-1', 4);

      expect(result, isNull);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, 'Gagal update kamar di database');
      expect(provider.items.first.jumlahKamar, 2);
    });

    test('updateKamar alias memanggil updateJumlahKamar dengan benar',
        () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 2);

      repo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createSampleKos(id: id, jumlahKamar: jumlahKamar);
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final result = await provider.updateKamar('kos-1', 6);

      expect(result, isNotNull);
      expect(result!.jumlahKamar, 6);
      expect(provider.items.first.jumlahKamar, 6);
    });

    test('incrementJumlahKamar menambah jumlah kamar sebesar 1', () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 3);

      repo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createSampleKos(id: id, jumlahKamar: jumlahKamar);
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final result = await provider.incrementJumlahKamar('kos-1');

      expect(result, isNotNull);
      expect(result!.jumlahKamar, 4);
      expect(provider.items.first.jumlahKamar, 4);
    });

    test('decrementJumlahKamar mengurangi jumlah kamar sebesar 1', () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 3);

      repo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        return _createSampleKos(id: id, jumlahKamar: jumlahKamar);
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final result = await provider.decrementJumlahKamar('kos-1');

      expect(result, isNotNull);
      expect(result!.jumlahKamar, 2);
      expect(provider.items.first.jumlahKamar, 2);
    });

    test(
        'decrementJumlahKamar saat kamar 0 tidak memanggil repository',
        () async {
      final repo = _FakeKosRepository();
      final kos1 = _createSampleKos(id: 'kos-1', jumlahKamar: 0);

      var repoCalled = false;
      repo.onUpdateJumlahKamar = (id, jumlahKamar) async {
        repoCalled = true;
        return _createSampleKos(id: id, jumlahKamar: jumlahKamar);
      };

      final provider = MyKosProvider(repository: repo, userId: 'user-1');
      provider.setItems([kos1]);

      final result = await provider.decrementJumlahKamar('kos-1');

      expect(result, isNotNull);
      expect(result!.jumlahKamar, 0);
      expect(repoCalled, isFalse);
      expect(provider.items.first.jumlahKamar, 0);
    });
  });
}
