import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _QueryRecorder {
  String? lastTable;
  String? lastColumns;
  String? lastIlikeColumn;
  String? lastIlikePattern;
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
  PostgrestTransformBuilder<PostgrestList> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    _recorder.lastOrderColumn = column;
    _recorder.lastOrderAscending = ascending;
    return _FakePostgrestTransformBuilder(() async {
      final rows = await _resultFuture();
      final ilikeColumn = _recorder.lastIlikeColumn;
      final ilikePattern = _recorder.lastIlikePattern;
      if (ilikeColumn != null && ilikePattern != null) {
        final keyword = ilikePattern.replaceAll('%', '').toLowerCase();
        return rows.where((row) {
          final value = row[ilikeColumn]?.toString().toLowerCase() ?? '';
          return value.contains(keyword);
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
}) {
  return <String, dynamic>{
    'id': id,
    'user_id': 'user-1',
    'nama': nama,
    'alamat': alamat,
    'harga': 750000,
    'tipe': 'Putri',
    'fasilitas_wifi': true,
    'fasilitas_ac': false,
    'fasilitas_kmd': true,
    'fasilitas_parkir': true,
    'fasilitas_kasur_lemari': false,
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
}
