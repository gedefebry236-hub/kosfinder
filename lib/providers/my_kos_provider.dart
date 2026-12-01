// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola state daftar kos milik pemilik dan operasi CRUD
/// (tambah [US07], ubah [US08], dan hapus [US09]).
class MyKosProvider extends ChangeNotifier {
  MyKosProvider({
    KosRepository? repository,
    String? userId,
  })  : _repository = repository ?? KosRepository(),
        _userId = userId;

  final KosRepository _repository;

  List<Kos> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _userId;

  /// Daftar kos milik pemilik yang berhasil dimuat.
  List<Kos> get items => List.unmodifiable(_items);

  /// Alias untuk [items].
  List<Kos> get kosList => items;

  /// Bernilai `true` saat operasi asynchronous sedang berlangsung.
  bool get isLoading => _isLoading;

  /// Pesan error terakhir jika operasi gagal, atau `null` jika berhasil.
  String? get errorMessage => _errorMessage;

  /// Bernilai `true` jika operasi terakhir mengalami error.
  bool get hasError => _errorMessage != null;

  /// Bernilai `true` jika daftar kos kosong.
  bool get isEmpty => _items.isEmpty;

  /// Bernilai `true` jika daftar kos memiliki minimal satu kos.
  bool get isNotEmpty => _items.isNotEmpty;

  /// Jumlah kos milik pemilik dalam state saat ini.
  int get count => _items.length;

  /// User ID pemilik yang saat ini diasosiasikan dengan provider.
  String? get userId => _userId;

  /// Mengatur User ID pemilik secara manual.
  void setUserId(String? userId) {
    _userId = userId;
  }

  /// Menyelaraskan [userId] dengan status autentikasi saat ini.
  ///
  /// Jika [userId] berubah (mis. saat logout atau login akun pemilik baru),
  /// daftar kos dan pesan error di-reset. Jika [userId] baru tidak kosong,
  /// daftar kos akan otomatis di-fetch ulang.
  void syncUserId(String? userId) {
    final normalized = (userId != null && userId.isEmpty) ? null : userId;
    final currentNormalized =
        (_userId != null && _userId!.isEmpty) ? null : _userId;
    if (currentNormalized == normalized) {
      return;
    }

    _userId = normalized;
    _items = const [];
    _errorMessage = null;

    if (normalized != null) {
      Future.microtask(() {
        if (_userId == normalized) {
          fetchMyKos(normalized);
        }
      });
    } else {
      Future.microtask(notifyListeners);
    }
  }

  /// Mengatur daftar kos secara manual (berguna untuk pengujian atau seeding state).
  void setItems(List<Kos> items) {
    _items = List<Kos>.from(items);
    notifyListeners();
  }

  /// Menghapus pesan error yang sedang aktif.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Mengambil seluruh kos milik pemilik dari [KosRepository] berdasarkan [userId].
  Future<void> fetchMyKos([String? userId]) async {
    final targetUserId = userId ?? _userId;
    if (targetUserId == null || targetUserId.isEmpty) {
      _errorMessage = 'User ID tidak valid atau belum ditentukan.';
      notifyListeners();
      return;
    }

    _userId = targetUserId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.getMyKos(targetUserId);
    } catch (e) {
      _errorMessage = _extractErrorMessage(
        e,
        'Gagal memuat daftar kos milik Anda. Periksa koneksi internet.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias untuk [fetchMyKos].
  Future<void> getMyKos([String? userId]) => fetchMyKos(userId);

  /// Alias untuk [fetchMyKos].
  Future<void> loadMyKos([String? userId]) => fetchMyKos(userId);

  /// Memuat ulang daftar kos untuk user ID yang aktif saat ini.
  Future<void> refresh() => fetchMyKos(_userId);

  /// Menambahkan kos baru ke database dan memperbarui state daftar kos [US07].
  ///
  /// Mengembalikan objek [Kos] yang berhasil disimpan, atau `null` jika gagal.
  Future<Kos?> insertKos({
    String? userId,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool? wifi,
    bool? ac,
    bool? kmd,
    bool? parkir,
    bool? kasurLemari,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) async {
    final effectiveUserId = userId ?? _userId;
    if (effectiveUserId == null || effectiveUserId.isEmpty) {
      _errorMessage = 'User ID tidak valid atau belum login.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newKos = await _repository.insertKos(
        userId: effectiveUserId,
        nama: nama,
        alamat: alamat,
        harga: harga,
        tipe: tipe,
        jumlahKamar: jumlahKamar,
        noHp: noHp,
        deskripsi: deskripsi,
        fasilitasWifi: wifi ?? fasilitasWifi,
        fasilitasAc: ac ?? fasilitasAc,
        fasilitasKmd: kmd ?? fasilitasKmd,
        fasilitasParkir: parkir ?? fasilitasParkir,
        fasilitasKasurLemari: kasurLemari ?? fasilitasKasurLemari,
      );

      _items = [newKos, ..._items];
      _errorMessage = null;
      return newKos;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e, 'Gagal menambahkan kos baru.');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias untuk [insertKos] untuk menambah kos baru [US07].
  Future<Kos?> addKos({
    String? userId,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool? wifi,
    bool? ac,
    bool? kmd,
    bool? parkir,
    bool? kasurLemari,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) =>
      insertKos(
        userId: userId,
        nama: nama,
        alamat: alamat,
        harga: harga,
        tipe: tipe,
        jumlahKamar: jumlahKamar,
        noHp: noHp,
        deskripsi: deskripsi,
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

  /// Memperbarui kos yang sudah ada dan memperbarui state daftar kos [US08].
  ///
  /// Mengembalikan objek [Kos] yang telah diperbarui, atau `null` jika gagal.
  Future<Kos?> updateKos({
    required String id,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool? wifi,
    bool? ac,
    bool? kmd,
    bool? parkir,
    bool? kasurLemari,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedKos = await _repository.updateKos(
        id: id,
        nama: nama,
        alamat: alamat,
        harga: harga,
        tipe: tipe,
        jumlahKamar: jumlahKamar,
        noHp: noHp,
        deskripsi: deskripsi,
        fasilitasWifi: wifi ?? fasilitasWifi,
        fasilitasAc: ac ?? fasilitasAc,
        fasilitasKmd: kmd ?? fasilitasKmd,
        fasilitasParkir: parkir ?? fasilitasParkir,
        fasilitasKasurLemari: kasurLemari ?? fasilitasKasurLemari,
      );

      _items =
          _items.map((item) => item.id == id ? updatedKos : item).toList();
      _errorMessage = null;
      return updatedKos;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e, 'Gagal memperbarui data kos.');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias untuk [updateKos] untuk mengubah data kos [US08].
  Future<Kos?> editKos({
    required String id,
    required String nama,
    required String alamat,
    required int harga,
    required String tipe,
    required int jumlahKamar,
    required String noHp,
    String? deskripsi,
    bool? wifi,
    bool? ac,
    bool? kmd,
    bool? parkir,
    bool? kasurLemari,
    bool fasilitasWifi = false,
    bool fasilitasAc = false,
    bool fasilitasKmd = false,
    bool fasilitasParkir = false,
    bool fasilitasKasurLemari = false,
  }) =>
      updateKos(
        id: id,
        nama: nama,
        alamat: alamat,
        harga: harga,
        tipe: tipe,
        jumlahKamar: jumlahKamar,
        noHp: noHp,
        deskripsi: deskripsi,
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

  /// Menghapus kos berdasarkan [id] dan memperbarui state daftar kos [US09].
  ///
  /// Mengembalikan `true` jika berhasil, atau `false` jika gagal.
  Future<bool> deleteKos(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteKos(id);
      _items = _items.where((item) => item.id != id).toList();
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e, 'Gagal menghapus kos.');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias untuk [deleteKos] untuk menghapus kos [US09].
  Future<bool> removeKos(String id) => deleteKos(id);

  /// Memperbarui jumlah kamar kos berdasarkan [id] dan [jumlahKamar] [T26, T27, PRD §3 bonus].
  ///
  /// [jumlahKamar] harus berupa bilangan bulat tidak negatif (>= 0).
  /// Mengembalikan objek [Kos] yang berhasil diperbarui, atau `null` jika gagal.
  Future<Kos?> updateJumlahKamar(String id, int jumlahKamar) async {
    if (jumlahKamar < 0) {
      _errorMessage = 'Jumlah kamar tidak boleh kurang dari 0.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedKos = await _repository.updateJumlahKamar(id, jumlahKamar);
      _items =
          _items.map((item) => item.id == id ? updatedKos : item).toList();
      _errorMessage = null;
      return updatedKos;
    } catch (e) {
      _errorMessage =
          _extractErrorMessage(e, 'Gagal memperbarui jumlah kamar.');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias untuk [updateJumlahKamar].
  Future<Kos?> updateKamar(String id, int jumlahKamar) =>
      updateJumlahKamar(id, jumlahKamar);

  /// Menambah jumlah kamar kos sebanyak 1 secara cepat [T27].
  Future<Kos?> incrementJumlahKamar(String id) async {
    final kos = findById(id);
    if (kos == null) return null;
    return updateJumlahKamar(id, kos.jumlahKamar + 1);
  }

  /// Mengurangi jumlah kamar kos sebanyak 1 secara cepat (minimal 0) [T27].
  Future<Kos?> decrementJumlahKamar(String id) async {
    final kos = findById(id);
    if (kos == null) return null;
    if (kos.jumlahKamar <= 0) return kos;
    return updateJumlahKamar(id, kos.jumlahKamar - 1);
  }

  /// Mencari kos di dalam daftar yang sedang dimuat berdasarkan [id].
  Kos? findById(String id) {
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  String _extractErrorMessage(Object error, String defaultMessage) {
    if (error is PostgrestException) {
      return error.message;
    }
    if (error is AuthException) {
      return error.message;
    }
    return defaultMessage;
  }
}
