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
  /// Parameter pencarian & filter:
  /// - [area]: Jika diisi, memfilter kolom `alamat` secara case-insensitive (`ilike`).
  /// - [maxPrice]: Jika diisi, memfilter kolom `harga` <= [maxPrice] (`lte`).
  /// - [wifi] / [fasilitasWifi]: Jika `true`, memfilter `fasilitas_wifi` = `true`.
  /// - [ac] / [fasilitasAc]: Jika `true`, memfilter `fasilitas_ac` = `true`.
  /// - [kmd] / [fasilitasKmd]: Jika `true`, memfilter `fasilitas_kmd` = `true`.
  /// - [parkir] / [fasilitasParkir]: Jika `true`, memfilter `fasilitas_parkir` = `true`.
  /// - [kasurLemari] / [fasilitasKasurLemari]: Jika `true`, memfilter `fasilitas_kasur_lemari` = `true`.
  ///
  /// Semua kondisi yang aktif digabungkan dengan logika AND.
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
  }) async {
    var query = _supabase.from('kos').select();

    final trimmedArea = area?.trim();
    if (trimmedArea != null && trimmedArea.isNotEmpty) {
      query = query.ilike('alamat', '%$trimmedArea%');
    }

    if (maxPrice != null) {
      query = query.lte('harga', maxPrice);
    }

    if ((wifi ?? fasilitasWifi) == true) {
      query = query.eq('fasilitas_wifi', true);
    }

    if ((ac ?? fasilitasAc) == true) {
      query = query.eq('fasilitas_ac', true);
    }

    if ((kmd ?? fasilitasKmd) == true) {
      query = query.eq('fasilitas_kmd', true);
    }

    if ((parkir ?? fasilitasParkir) == true) {
      query = query.eq('fasilitas_parkir', true);
    }

    if ((kasurLemari ?? fasilitasKasurLemari) == true) {
      query = query.eq('fasilitas_kasur_lemari', true);
    }

    final rows = await query.order('created_at', ascending: false);

    return rows.map(Kos.fromJson).toList();
  }
}
