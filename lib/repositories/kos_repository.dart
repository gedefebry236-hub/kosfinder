import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Repository untuk mengakses data tabel `kos` di Supabase.
class KosRepository {
  KosRepository({this._client});

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  /// Mengambil seluruh data kos, diurutkan dari yang paling baru (`created_at` desc).
  Future<List<Kos>> getAllKos() => searchKos();

  /// Mengambil daftar kos, diurutkan dari yang paling baru (`created_at` desc).
  ///
  /// Jika [area] diisi (tidak kosong setelah trim), hasil difilter secara
  /// case-insensitive terhadap kolom `alamat` menggunakan operator `ilike`.
  Future<List<Kos>> searchKos({String? area}) async {
    var query = _supabase.from('kos').select();

    final trimmedArea = area?.trim();
    if (trimmedArea != null && trimmedArea.isNotEmpty) {
      query = query.ilike('alamat', '%$trimmedArea%');
    }

    final rows = await query.order('created_at', ascending: false);

    return rows.map(Kos.fromJson).toList();
  }
}
