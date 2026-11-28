import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Repository untuk mengakses data tabel `kos` di Supabase.
class KosRepository {
  KosRepository({this._client});

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  /// Mengambil seluruh data kos, diurutkan dari yang paling baru (`created_at` desc).
  Future<List<Kos>> getAllKos() async {
    final rows = await _supabase
        .from('kos')
        .select()
        .order('created_at', ascending: false);

    return rows.map(Kos.fromJson).toList();
  }
}
