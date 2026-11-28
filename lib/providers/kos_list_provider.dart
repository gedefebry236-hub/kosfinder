import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola state daftar kos (loading, data, dan error).
class KosListProvider extends ChangeNotifier {
  KosListProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  final KosRepository _repository;

  List<Kos> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;

  /// Daftar kos yang berhasil dimuat.
  List<Kos> get items => List.unmodifiable(_items);

  /// Bernilai `true` saat data kos sedang diambil dari repository.
  bool get isLoading => _isLoading;

  /// Pesan error jika pengambilan data gagal, atau `null` jika tidak ada error.
  String? get errorMessage => _errorMessage;

  /// Mengambil daftar kos terbaru dari [KosRepository].
  Future<void> fetchKos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.getAllKos();
    } catch (_) {
      _errorMessage = 'Gagal memuat daftar kos. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
