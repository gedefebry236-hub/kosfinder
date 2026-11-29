import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Recorder {
  String? table;
  String? ilikeColumn;
  String? ilikePattern;
  final List<MapEntry<String, Object>> lteFilters = [];
  final List<MapEntry<String, Object>> eqFilters = [];
  String? orderColumn;
  bool? orderAscending;
  PostgrestMap? insertedData;
  PostgrestMap? updatedData;
  bool deleteCalled = false;
  bool selectCalled = false;
}

class _FakeClient implements SupabaseClient {
  _FakeClient(this._builder, this._recorder);

  final _FakeQueryBuilder _builder;
  final _Recorder _recorder;

  @override
  SupabaseQueryBuilder from(String table) {
    _recorder.table = table;
    return _builder;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeQueryBuilder implements SupabaseQueryBuilder {
  const _FakeQueryBuilder(this._recorder, this._rows, {this.error});

  final _Recorder _recorder;
  final PostgrestList _rows;
  final Object? error;

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    _recorder.selectCalled = true;
    return _FakeFilterBuilder<PostgrestList>(_recorder, _rows, error: error);
  }

  @override
  PostgrestFilterBuilder<PostgrestList> insert(
    Object values, {
    bool defaultToNull = true,
  }) {
    _recorder.insertedData = values as PostgrestMap;
    return _FakeFilterBuilder<PostgrestList>(_recorder, _rows, error: error);
  }

  @override
  PostgrestFilterBuilder<PostgrestList> update(Object values) {
    _recorder.updatedData = values as PostgrestMap;
    return _FakeFilterBuilder<PostgrestList>(_recorder, _rows, error: error);
  }

  @override
  PostgrestFilterBuilder<PostgrestList> delete() {
    _recorder.deleteCalled = true;
    return _FakeFilterBuilder<PostgrestList>(_recorder, _rows, error: error);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFilterBuilder<T> implements PostgrestFilterBuilder<T> {
  const _FakeFilterBuilder(this._recorder, this._rows, {this.error});

  final _Recorder _recorder;
  final PostgrestList _rows;
  final Object? error;

  PostgrestList _applyFilters() {
    var result = List<PostgrestMap>.from(_rows);
    if (_recorder.ilikeColumn != null && _recorder.ilikePattern != null) {
      final keyword = _recorder.ilikePattern!.replaceAll('%', '').toLowerCase();
      result = result.where((row) {
        final val = row[_recorder.ilikeColumn]?.toString().toLowerCase() ?? '';
        return val.contains(keyword);
      }).toList();
    }
    for (final f in _recorder.lteFilters) {
      if (f.value is num) {
        result = result.where((row) {
          final v = row[f.key];
          return v is num && v <= (f.value as num);
        }).toList();
      }
    }
    for (final f in _recorder.eqFilters) {
      result = result.where((row) => row[f.key] == f.value).toList();
    }
    return result;
  }

  Future<T> get _future {
    if (error != null) return Future<T>.error(error!);
    return Future<T>.value(_applyFilters() as T);
  }

  @override
  PostgrestFilterBuilder<T> ilike(String column, String pattern) {
    _recorder.ilikeColumn = column;
    _recorder.ilikePattern = pattern;
    return this;
  }

  @override
  PostgrestFilterBuilder<T> lte(String column, Object value) {
    _recorder.lteFilters.add(MapEntry(column, value));
    return this;
  }

  @override
  PostgrestFilterBuilder<T> eq(String column, Object value) {
    _recorder.eqFilters.add(MapEntry(column, value));
    return this;
  }

  @override
  PostgrestTransformBuilder<T> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    _recorder.orderColumn = column;
    _recorder.orderAscending = ascending;
    return _FakeTransformBuilder<T>(_future);
  }

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    _recorder.selectCalled = true;
    return _FakeFilterBuilder<PostgrestList>(_recorder, _rows, error: error);
  }

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    final mapped = _future.then((value) {
      if (value is List && value.isNotEmpty) {
        return value.first as PostgrestMap;
      }
      throw StateError('No rows');
    });
    return _FakeTransformBuilder<PostgrestMap>(mapped);
  }

  @override
  Stream<T> asStream() => _future.asStream();

  @override
  Future<T> catchError(Function onError, {bool Function(Object error)? test}) =>
      _future.catchError(onError, test: test);

  @override
  Future<R> then<R>(FutureOr<R> Function(T value) onValue,
          {Function? onError}) =>
      _future.then(onValue, onError: onError);

  @override
  Future<T> timeout(Duration timeLimit,
          {FutureOr<T> Function()? onTimeout}) =>
      _future.timeout(timeLimit, onTimeout: onTimeout);

  @override
  Future<T> whenComplete(FutureOr<void> Function() action) =>
      _future.whenComplete(action);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTransformBuilder<T> implements PostgrestTransformBuilder<T> {
  const _FakeTransformBuilder(this._future);

  final Future<T> _future;

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    final mapped = _future.then((value) {
      if (value is List && value.isNotEmpty) {
        return value.first as PostgrestMap;
      }
      throw StateError('No rows');
    });
    return _FakeTransformBuilder<PostgrestMap>(mapped);
  }

  @override
  Stream<T> asStream() => _future.asStream();

  @override
  Future<T> catchError(Function onError, {bool Function(Object error)? test}) =>
      _future.catchError(onError, test: test);

  @override
  Future<R> then<R>(FutureOr<R> Function(T value) onValue,
          {Function? onError}) =>
      _future.then(onValue, onError: onError);

  @override
  Future<T> timeout(Duration timeLimit,
          {FutureOr<T> Function()? onTimeout}) =>
      _future.timeout(timeLimit, onTimeout: onTimeout);

  @override
  Future<T> whenComplete(FutureOr<void> Function() action) =>
      _future.whenComplete(action);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PostgrestMap _sampleRow({
  required String id,
  required String nama,
  required String createdAt,
  String alamat = 'Singaraja',
  int jumlahKamar = 2,
  int harga = 750000,
  bool wifi = true,
  bool ac = false,
}) {
  return <String, dynamic>{
    'id': id,
    'user_id': 'user-1',
    'nama': nama,
    'alamat': alamat,
    'harga': harga,
    'tipe': 'Putri',
    'fasilitas_wifi': wifi,
    'fasilitas_ac': ac,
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

({_Recorder recorder, KosRepository repo}) _createRepo(
  PostgrestList rows, {
  Object? error,
}) {
  final recorder = _Recorder();
  final builder = _FakeQueryBuilder(recorder, rows, error: error);
  final client = _FakeClient(builder, recorder);
  return (recorder: recorder, repo: KosRepository(client: client));
}

void main() {
  group('KosRepository.getAllKos & searchKos', () {
    test('getAllKos mengembalikan List<Kos> urut created_at desc', () async {
      final rows = PostgrestList.of([
        _sampleRow(
          id: 'kos-2',
          nama: 'Kos Terbaru',
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleRow(
          id: 'kos-1',
          nama: 'Kos Lama',
          createdAt: '2026-11-27T10:00:00.000Z',
          jumlahKamar: 0,
        ),
      ]);

      final (:recorder, :repo) = _createRepo(rows);
      final result = await repo.getAllKos();

      expect(recorder.table, 'kos');
      expect(recorder.orderColumn, 'created_at');
      expect(recorder.orderAscending, isFalse);
      expect(result, hasLength(2));
      expect(result[0].id, 'kos-2');
      expect(result[1].isPenuh, isTrue);
    });

    test('searchKos memfilter area, harga maks, dan fasilitas dengan AND',
        () async {
      final rows = PostgrestList.of([
        _sampleRow(
          id: 'kos-1',
          nama: 'Kos Lengkap Singaraja',
          alamat: 'Singaraja Kota',
          harga: 750000,
          wifi: true,
          ac: true,
          createdAt: '2026-11-28T10:00:00.000Z',
        ),
        _sampleRow(
          id: 'kos-2',
          nama: 'Kos Mahal',
          alamat: 'Singaraja Selatan',
          harga: 950000,
          wifi: true,
          ac: true,
          createdAt: '2026-11-28T09:00:00.000Z',
        ),
      ]);

      final (:recorder, :repo) = _createRepo(rows);
      final result = await repo.searchKos(
        area: 'Singaraja',
        maxPrice: 800000,
        wifi: true,
        ac: true,
      );

      expect(result, hasLength(1));
      expect(result.first.id, 'kos-1');
    });

    test('getAllKos meneruskan error saat query gagal', () async {
      final (:recorder, :repo) = _createRepo(
        [],
        error: const PostgrestException(message: 'Koneksi gagal'),
      );

      await expectLater(
        repo.getAllKos(),
        throwsA(isA<PostgrestException>()),
      );
    });
  });

  group('KosRepository CRUD (T20)', () {
    test('getMyKos mengambil kos milik user tertentu urut created_at desc',
        () async {
      final rows = PostgrestList.of([
        _sampleRow(
          id: 'kos-a',
          nama: 'Kos Pemilik 1',
          createdAt: '2026-11-28T12:00:00.000Z',
        ),
      ]);

      final (:recorder, :repo) = _createRepo(rows);
      final result = await repo.getMyKos('user-1');

      expect(recorder.table, 'kos');
      expect(
        recorder.eqFilters
            .any((e) => e.key == 'user_id' && e.value == 'user-1'),
        isTrue,
      );
      expect(recorder.orderColumn, 'created_at');
      expect(recorder.orderAscending, isFalse);
      expect(result, hasLength(1));
      expect(result.first.id, 'kos-a');
    });

    test('insertKos mengirim data baru dan mengembalikan Kos', () async {
      final serverRow = _sampleRow(
        id: 'kos-new',
        nama: 'Kos Baru',
        createdAt: '2026-11-29T01:00:00.000Z',
      );

      final (:recorder, :repo) = _createRepo([serverRow]);
      final result = await repo.insertKos(
        userId: 'user-1',
        nama: 'Kos Baru',
        alamat: 'Singaraja',
        harga: 750000,
        tipe: 'Putri',
        jumlahKamar: 2,
        noHp: '081234567890',
        deskripsi: 'Dekat kampus',
        fasilitasWifi: true,
      );

      expect(recorder.table, 'kos');
      expect(recorder.insertedData!['user_id'], 'user-1');
      expect(recorder.insertedData!['nama'], 'Kos Baru');
      expect(result.id, 'kos-new');
    });

    test('updateKos memperbarui data berdasarkan id dan mengembalikan Kos',
        () async {
      final updatedRow = _sampleRow(
        id: 'kos-1',
        nama: 'Kos Updated',
        harga: 900000,
        createdAt: '2026-11-28T10:00:00.000Z',
      );

      final (:recorder, :repo) = _createRepo([updatedRow]);
      final result = await repo.updateKos(
        id: 'kos-1',
        nama: 'Kos Updated',
        alamat: 'Singaraja',
        harga: 900000,
        tipe: 'Campur',
        jumlahKamar: 3,
        noHp: '081234567890',
        fasilitasWifi: true,
        fasilitasAc: true,
      );

      expect(recorder.table, 'kos');
      expect(recorder.updatedData!['nama'], 'Kos Updated');
      expect(
        recorder.eqFilters.any((e) => e.key == 'id' && e.value == 'kos-1'),
        isTrue,
      );
      expect(result.id, 'kos-1');
    });

    test('deleteKos menghapus kos berdasarkan id', () async {
      final (:recorder, :repo) = _createRepo([]);
      await repo.deleteKos('kos-del');

      expect(recorder.table, 'kos');
      expect(recorder.deleteCalled, isTrue);
      expect(
        recorder.eqFilters.any((e) => e.key == 'id' && e.value == 'kos-del'),
        isTrue,
      );
    });

    test('meneruskan error Supabase saat operasi CRUD gagal', () async {
      final (:recorder, :repo) = _createRepo(
        [],
        error: const PostgrestException(message: 'Operasi gagal'),
      );

      await expectLater(
        repo.getMyKos('user-1'),
        throwsA(isA<PostgrestException>()),
      );
      await expectLater(
        repo.deleteKos('kos-del'),
        throwsA(isA<PostgrestException>()),
      );
    });
  });

  group('KosRepository.updateJumlahKamar (T26)', () {
    test('updateJumlahKamar memperbarui jumlah kamar dan mengembalikan Kos',
        () async {
      final updatedRow = _sampleRow(
        id: 'kos-1',
        nama: 'Kos Updated',
        jumlahKamar: 5,
        createdAt: '2026-11-28T10:00:00.000Z',
      );

      final (:recorder, :repo) = _createRepo([updatedRow]);
      final result = await repo.updateJumlahKamar('kos-1', 5);

      expect(recorder.table, 'kos');
      expect(recorder.updatedData!['jumlah_kamar'], 5);
      expect(
        recorder.eqFilters.any((e) => e.key == 'id' && e.value == 'kos-1'),
        isTrue,
      );
      expect(recorder.selectCalled, isTrue);
      expect(result.id, 'kos-1');
      expect(result.jumlahKamar, 5);
      expect(result.isPenuh, isFalse);
    });

    test('updateJumlahKamar dengan 0 menghasilkan kos dengan isPenuh true',
        () async {
      final updatedRow = _sampleRow(
        id: 'kos-1',
        nama: 'Kos Penuh',
        jumlahKamar: 0,
        createdAt: '2026-11-28T10:00:00.000Z',
      );

      final (:recorder, :repo) = _createRepo([updatedRow]);
      final result = await repo.updateJumlahKamar('kos-1', 0);

      expect(recorder.table, 'kos');
      expect(recorder.updatedData!['jumlah_kamar'], 0);
      expect(result.jumlahKamar, 0);
      expect(result.isPenuh, isTrue);
    });

    test('updateJumlahKamar meneruskan error saat query gagal', () async {
      final (:recorder, :repo) = _createRepo(
        [],
        error: const PostgrestException(message: 'Gagal update kamar'),
      );

      await expectLater(
        repo.updateJumlahKamar('kos-1', 3),
        throwsA(isA<PostgrestException>()),
      );
    });
  });
}
