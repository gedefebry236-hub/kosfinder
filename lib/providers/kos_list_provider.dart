import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola state daftar kos (loading, data, dan error),
/// serta mendukung pencarian berdasarkan area dan filter (harga maks & fasilitas).
class KosListProvider extends ChangeNotifier {
  KosListProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  final KosRepository _repository;

  List<Kos> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;

  String? _area;
  int? _maxPrice;
  bool? _wifi;
  bool? _ac;
  bool? _kmd;
  bool? _parkir;
  bool? _kasurLemari;

  /// Daftar kos yang berhasil dimuat.
  List<Kos> get items => List.unmodifiable(_items);

  /// Bernilai `true` saat data kos sedang diambil dari repository.
  bool get isLoading => _isLoading;

  /// Pesan error jika pengambilan data gagal, atau `null` jika tidak ada error.
  String? get errorMessage => _errorMessage;

  /// Kata kunci pencarian area yang sedang aktif, jika ada.
  String? get area => _area;

  /// Filter harga maksimal yang sedang aktif, jika ada.
  int? get maxPrice => _maxPrice;

  /// Filter fasilitas WiFi yang sedang aktif.
  bool? get wifi => _wifi;
  bool? get fasilitasWifi => _wifi;

  /// Filter fasilitas AC yang sedang aktif.
  bool? get ac => _ac;
  bool? get fasilitasAc => _ac;

  /// Filter fasilitas Kamar Mandi Dalam yang sedang aktif.
  bool? get kmd => _kmd;
  bool? get fasilitasKmd => _kmd;

  /// Filter fasilitas Parkir yang sedang aktif.
  bool? get parkir => _parkir;
  bool? get fasilitasParkir => _parkir;

  /// Filter fasilitas Kasur & Lemari yang sedang aktif.
  bool? get kasurLemari => _kasurLemari;
  bool? get fasilitasKasurLemari => _kasurLemari;

  /// Bernilai `true` jika sedang ada filter atau pencarian aktif.
  bool get isFiltered =>
      (_area != null && _area!.trim().isNotEmpty) ||
      _maxPrice != null ||
      _wifi == true ||
      _ac == true ||
      _kmd == true ||
      _parkir == true ||
      _kasurLemari == true;

  /// Alias untuk [isFiltered].
  bool get hasActiveFilter => isFiltered;

  /// Mengambil daftar kos dari [KosRepository] dengan parameter pencarian dan filter opsional.
  ///
  /// Parameter pencarian & filter:
  /// - [area]: Pencarian nama area/alamat.
  /// - [maxPrice]: Batas maksimal harga kos.
  /// - [wifi] / [fasilitasWifi]: Filter fasilitas WiFi.
  /// - [ac] / [fasilitasAc]: Filter fasilitas AC.
  /// - [kmd] / [fasilitasKmd]: Filter fasilitas Kamar Mandi Dalam.
  /// - [parkir] / [fasilitasParkir]: Filter fasilitas Parkir Motor.
  /// - [kasurLemari] / [fasilitasKasurLemari]: Filter fasilitas Kasur & Lemari.
  Future<void> fetchKos({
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
  }) async {
    _isLoading = true;
    _errorMessage = null;

    _area = area;
    _maxPrice = maxPrice;
    _wifi = wifi ?? fasilitasWifi;
    _ac = ac ?? fasilitasAc;
    _kmd = kmd ?? fasilitasKmd;
    _parkir = parkir ?? fasilitasParkir;
    _kasurLemari = kasurLemari ?? fasilitasKasurLemari;

    notifyListeners();

    try {
      _items = await _repository.searchKos(
        area: _area,
        maxPrice: _maxPrice,
        wifi: _wifi,
        ac: _ac,
        kmd: _kmd,
        parkir: _parkir,
        kasurLemari: _kasurLemari,
      );
    } catch (_) {
      _errorMessage = 'Gagal memuat daftar kos. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias untuk [fetchKos] dengan parameter pencarian dan filter.
  Future<void> searchKos({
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
      fetchKos(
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

  /// Memuat ulang data dengan parameter pencarian dan filter yang sedang aktif.
  Future<void> refresh() {
    return fetchKos(
      area: _area,
      maxPrice: _maxPrice,
      wifi: _wifi,
      ac: _ac,
      kmd: _kmd,
      parkir: _parkir,
      kasurLemari: _kasurLemari,
    );
  }

  /// Menghapus filter harga dan fasilitas, namun mempertahankan parameter pencarian area.
  Future<void> clearFilters() {
    return fetchKos(
      area: _area,
      maxPrice: null,
      wifi: null,
      ac: null,
      kmd: null,
      parkir: null,
      kasurLemari: null,
    );
  }

  /// Menghapus kata kunci pencarian area, namun mempertahankan filter harga dan fasilitas.
  Future<void> clearSearch() {
    return fetchKos(
      area: null,
      maxPrice: _maxPrice,
      wifi: _wifi,
      ac: _ac,
      kmd: _kmd,
      parkir: _parkir,
      kasurLemari: _kasurLemari,
    );
  }

  /// Mereset seluruh pencarian dan filter ke kondisi awal (memuat semua kos tanpa filter).
  Future<void> reset() => fetchKos();
}
