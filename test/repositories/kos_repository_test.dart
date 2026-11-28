import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _QueryRecorder {
  String? lastTable;
  String? lastColumns;
  String? lastIlikeColumn;
  String? lastIlikePattern;
  final List<MapEntry<String, Object>> lteFilters = [];
  final List<MapEntry<String, Object>> eqFilters = [];
  String? lastOrderColumn;
  bool? lastOrderAscending;
}

class _FakeSupabaseClient implements SupabaseClient {
  _FakeSupabaseClient(this._queryBuilder, this._recorder);

  final _FakeSupabaseQueryBuilder _queryBuilder;
  final _QueryRecorder _recorder;

  @override
  SupabaseQueryBuilder from(String table) {
    _recorder.lastTable = table;
    return _queryBuilder;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSupabaseQueryBuilder implements SupabaseQueryBuilder {
  _FakeSupabaseQueryBuilder(this._filterBuilder, this._recorder);

  final _FakePostgrestFilterBuilder _filterBuilder;
  final _QueryRecorder _recorder;

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    _recorder.lastColumns = columns;
    return _filterBuilder;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePostgrestFilterBuilder
    implements PostgrestFilterBuilder<PostgrestList> {
  _FakePostgrestFilterBuilder(this._resultFuture, this._recorder);

  final Future<PostgrestList> Function() _resultFuture;
  final _QueryRecorder _recorder;

  @override
  PostgrestFilterBuilder<PostgrestList> ilike(String column, String pattern) {
    _recorder.lastIlikeColumn = column;
    _recorder.lastIlikePattern = pattern;
    return this;
  }

  @override
  PostgrestFilterBuilder<PostgrestList> lte(String column, Object value) {
    _recorder.lteFilters.add(MapEntry(column, value));
    return this;
  }

  @override
  PostgrestFilterBuilder<PostgrestList> eq(String column, Object value) {
    _recorder.eqFilters.add(MapEntry(column, value));
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    _recorder.lastOrderColumn = column;
    _recorder.lastOrderAscending = ascending;
    return _FakePostgrestTransformBuilder(() async {
      var rows = await _resultFuture();
      final ilikeColumn = _recorder.lastIlikeColumn;
      final ilikePattern = _recorder.lastIlikePattern;
      if (ilikeColumn != null && ilikePattern != null) {
        final keyword = ilikePattern.replaceAll('%', '').toLowerCase();
        rows = rows.where((row) {
          final value = row[ilikeColumn]?.toString().toLowerCase() ?? '';
          return value.contains(keyword);
        }).toList();
      }
      for (final filter in _recorder.lteFilters) {
        final col = filter.key;
        final target = filter.value;
        if (target is num) {
          rows = rows.where((row) {
            final val = row[col];
            if (val is num) {
              return val <= target;
            }
            return false;
          }).toList();
        }
      }
      for (final filter in _recorder.eqFilters) {
        final col = filter.key;
        final target = filter.value;
        rows = rows.where((row) {
          return row[col] == target;
        }).toList();
      }
      return rows;
    }());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePostgrestTransformBuilder
    implements PostgrestTransformBuilder<PostgrestList> {
  _FakePostgrestTransformBuilder(this._future);

  final Future<PostgrestList> _future;

  @override
  Stream<PostgrestList> asStream() => _future.asStream();

  @override
  Future<PostgrestList> catchError(
    Function onError, {
    bool Function(Object error)? test,
  }) =>
      _future.catchError(onError, test: test);

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) =>
      _future.then(onValue, onError: onError);

  @override
  Future<PostgrestList> timeout(
    Duration timeLimit, {
    FutureOr<PostgrestList> Function()? onTimeout,
  }) =>
      _future.timeout(timeLimit, onTimeout: onTimeout);

  @override
  Future<PostgrestList> whenComplete(FutureOr<void> Function() action) =>
      _future.whenComplete(action);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _sampleKosRow({
  required String id,
  required String nama,
  required String createdAt,
  String alamat = 'Singaraja',
  int jumlahKamar = 2,
  int harga = 750000,
  bool fasilitasWifi = true,
  bool fasilitasAc = false,
  bool fasilitasKmd = true,
  bool fasilitasParkir = true,
  bool fasilitasKasurLemari = false,
}) {
  return <String, dynamic>{
    'id': id,
    'user_id': 'user-1',
    'nama': nama,
    'alamat': alamat,
    'harga': harga,
    'tipe': 'Putri',
    'fasilitas_wifi': fasilitasWifi,
    'fasilitas_ac': fasilitasAc,
    'fasilitas_kmd': fasilitasKmd,
    'fasilitas_parkir': fasilitasParkir,
    'fasilitas_kasur_lemari': fasilitasKasurLemari,
    'jumlah_kamar': jumlahKamar,
    'no_hp': '081234567890',
    'deskripsi': 'Dekat kampus',
    'created_at': createdAt,
    'updated_at': createdAt,
  };
}

void main() {
  group('KosRepository.getAllKos', () {
    test('mengembalikan List<Kos> urut created_at desc', () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-2',
          nama: 'Kos Terbaru',
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Lama',
          createdAt: '2026-11-27T10:00:00.000Z',
          jumlahKamar: 0,
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.getAllKos();

      expect(recorder.lastTable, 'kos');
      expect(recorder.lastColumns, '*');
      expect(recorder.lastOrderColumn, 'created_at');
      expect(recorder.lastOrderAscending, isFalse);

      expect(result, hasLength(2));
      expect(result[0].id, 'kos-2');
      expect(result[0].nama, 'Kos Terbaru');
      expect(result[0].isPenuh, isFalse);
      expect(result[1].id, 'kos-1');
      expect(result[1].nama, 'Kos Lama');
      expect(result[1].isPenuh, isTrue);
    });

    test('mengembalikan list kosong saat tidak ada data kos', () async {
      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => [], recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.getAllKos();

      expect(result, isEmpty);
    });

    test('meneruskan error saat query Supabase gagal', () async {
      final recorder = _QueryRecorder();
      final filterBuilder = _FakePostgrestFilterBuilder(
        () async => throw const PostgrestException(message: 'Koneksi gagal'),
        recorder,
      );
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      await expectLater(
        repository.getAllKos(),
        throwsA(isA<PostgrestException>()),
      );
    });
  });

  group('KosRepository.searchKos pencarian area', () {
    test('query "singaraja" mengembalikan kos dengan area "Singaraja"',
        () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Buleleng',
          alamat: 'Singaraja',
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-2',
          nama: 'Kos Renon',
          alamat: 'Denpasar',
          createdAt: '2026-11-27T10:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(area: 'singaraja');

      expect(recorder.lastTable, 'kos');
      expect(recorder.lastColumns, '*');
      expect(recorder.lastIlikeColumn, 'alamat');
      expect(recorder.lastIlikePattern, '%singaraja%');
      expect(recorder.lastOrderColumn, 'created_at');
      expect(recorder.lastOrderAscending, isFalse);

      expect(result, hasLength(1));
      expect(result.first.id, 'kos-1');
      expect(result.first.alamat, 'Singaraja');
    });

    test('mengembalikan list kosong jika area tidak cocok', () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Buleleng',
          alamat: 'Singaraja',
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(area: 'ubud');

      expect(recorder.lastIlikeColumn, 'alamat');
      expect(recorder.lastIlikePattern, '%ubud%');
      expect(result, isEmpty);
    });

    test('mengabaikan filter ilike jika area kosong atau hanya spasi',
        () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Buleleng',
          alamat: 'Singaraja',
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(area: '   ');

      expect(recorder.lastIlikeColumn, isNull);
      expect(recorder.lastIlikePattern, isNull);
      expect(result, hasLength(1));
    });
  });

  group('KosRepository.searchKos filter harga & fasilitas (logika AND)', () {
    test('filter harga <= 800000 + WiFi hanya mengembalikan kos yang sesuai (US03-AC1)',
        () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Sesuai',
          harga: 750000,
          fasilitasWifi: true,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-2',
          nama: 'Kos Mahal Tapi WiFi',
          harga: 900000,
          fasilitasWifi: true,
          createdAt: '2026-11-28T09:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-3',
          nama: 'Kos Murah Tanpa WiFi',
          harga: 600000,
          fasilitasWifi: false,
          createdAt: '2026-11-28T08:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-4',
          nama: 'Kos Mahal Tanpa WiFi',
          harga: 1200000,
          fasilitasWifi: false,
          createdAt: '2026-11-28T07:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(
        maxPrice: 800000,
        wifi: true,
      );

      expect(recorder.lastTable, 'kos');
      expect(recorder.lastColumns, '*');
      expect(
        recorder.lteFilters.any(
            (entry) => entry.key == 'harga' && entry.value == 800000),
        isTrue,
      );
      expect(
        recorder.eqFilters.any((entry) =>
            entry.key == 'fasilitas_wifi' && entry.value == true),
        isTrue,
      );
      expect(recorder.lastOrderColumn, 'created_at');
      expect(recorder.lastOrderAscending, isFalse);

      expect(result, hasLength(1));
      expect(result.first.id, 'kos-1');
      expect(result.first.nama, 'Kos Sesuai');
      expect(result.first.harga, 750000);
      expect(result.first.fasilitasWifi, isTrue);
    });

    test(
        'kombinasi filter ketat menghasilkan list kosong jika tidak ada yang cocok (US03-AC2)',
        () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos A',
          harga: 750000,
          fasilitasWifi: true,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(
        maxPrice: 400000,
        wifi: true,
      );

      expect(result, isEmpty);
    });

    test(
        'kombinasi area "Singaraja" + WiFi + AC memfilter dengan logika AND (US03-AC3)',
        () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Lengkap Singaraja',
          alamat: 'Singaraja Kota',
          fasilitasWifi: true,
          fasilitasAc: true,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-2',
          nama: 'Kos Singaraja Tanpa AC',
          alamat: 'Singaraja Selatan',
          fasilitasWifi: true,
          fasilitasAc: false,
          createdAt: '2026-11-28T09:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-3',
          nama: 'Kos Denpasar Lengkap',
          alamat: 'Denpasar Barat',
          fasilitasWifi: true,
          fasilitasAc: true,
          createdAt: '2026-11-28T08:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(
        area: 'Singaraja',
        wifi: true,
        ac: true,
      );

      expect(recorder.lastIlikeColumn, 'alamat');
      expect(recorder.lastIlikePattern, '%Singaraja%');
      expect(
        recorder.eqFilters.any((entry) =>
            entry.key == 'fasilitas_wifi' && entry.value == true),
        isTrue,
      );
      expect(
        recorder.eqFilters.any(
            (entry) => entry.key == 'fasilitas_ac' && entry.value == true),
        isTrue,
      );

      expect(result, hasLength(1));
      expect(result.first.id, 'kos-1');
      expect(result.first.alamat, 'Singaraja Kota');
      expect(result.first.fasilitasWifi, isTrue);
      expect(result.first.fasilitasAc, isTrue);
    });

    test('filter hanya harga maksimal', () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Murah',
          harga: 500000,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-2',
          nama: 'Kos Pas',
          harga: 800000,
          createdAt: '2026-11-28T09:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-3',
          nama: 'Kos Mahal',
          harga: 850000,
          createdAt: '2026-11-28T08:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(maxPrice: 800000);

      expect(
        recorder.lteFilters.any(
            (entry) => entry.key == 'harga' && entry.value == 800000),
        isTrue,
      );
      expect(result, hasLength(2));
      expect(result.map((k) => k.id), containsAll(['kos-1', 'kos-2']));
    });

    test('filter semua 5 fasilitas (kmd, parkir, kasurLemari)', () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Fasilitas Komplit',
          fasilitasWifi: true,
          fasilitasAc: true,
          fasilitasKmd: true,
          fasilitasParkir: true,
          fasilitasKasurLemari: true,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleKosRow(
          id: 'kos-2',
          nama: 'Kos Tanpa Parkir & Lemari',
          fasilitasWifi: true,
          fasilitasAc: true,
          fasilitasKmd: true,
          fasilitasParkir: false,
          fasilitasKasurLemari: false,
          createdAt: '2026-11-28T09:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(
        wifi: true,
        ac: true,
        kmd: true,
        parkir: true,
        kasurLemari: true,
      );

      expect(
        recorder.eqFilters.any((entry) =>
            entry.key == 'fasilitas_wifi' && entry.value == true),
        isTrue,
      );
      expect(
        recorder.eqFilters.any(
            (entry) => entry.key == 'fasilitas_ac' && entry.value == true),
        isTrue,
      );
      expect(
        recorder.eqFilters.any(
            (entry) => entry.key == 'fasilitas_kmd' && entry.value == true),
        isTrue,
      );
      expect(
        recorder.eqFilters.any((entry) =>
            entry.key == 'fasilitas_parkir' && entry.value == true),
        isTrue,
      );
      expect(
        recorder.eqFilters.any((entry) =>
            entry.key == 'fasilitas_kasur_lemari' && entry.value == true),
        isTrue,
      );

      expect(result, hasLength(1));
      expect(result.first.id, 'kos-1');
    });

    test('mendukung alias nama fasilitas (fasilitasWifi, fasilitasAc, dll)',
        () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos Alias',
          fasilitasWifi: true,
          fasilitasAc: true,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(
        fasilitasWifi: true,
        fasilitasAc: true,
      );

      expect(
        recorder.eqFilters.any((entry) =>
            entry.key == 'fasilitas_wifi' && entry.value == true),
        isTrue,
      );
      expect(
        recorder.eqFilters.any(
            (entry) => entry.key == 'fasilitas_ac' && entry.value == true),
        isTrue,
      );
      expect(result, hasLength(1));
    });

    test('fasilitas false atau null tidak menambahkan filter eq', () async {
      final rows = <Map<String, dynamic>>[
        _sampleKosRow(
          id: 'kos-1',
          nama: 'Kos A',
          fasilitasWifi: false,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
      ];

      final recorder = _QueryRecorder();
      final filterBuilder =
          _FakePostgrestFilterBuilder(() async => rows, recorder);
      final queryBuilder = _FakeSupabaseQueryBuilder(filterBuilder, recorder);
      final client = _FakeSupabaseClient(queryBuilder, recorder);
      final repository = KosRepository(client: client);

      final result = await repository.searchKos(
        wifi: false,
        ac: false,
      );

      expect(recorder.eqFilters, isEmpty);
      expect(result, hasLength(1));
    });
  });
}
