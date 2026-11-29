// ignore_for_file: prefer_initializing_formals
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Repository untuk mengakses data tabel `kos` di Supabase.
class KosRepository {
  
  KosRepository({
    SupabaseClient? client,
  }) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  /// Mengambil seluruh data kos, diurutkan dari yang paling baru (`created_at` desc).
  Future<List<Kos>> getAllKos() => searchKos();

  /// Mengambil daftar kos, diurutkan dari yang paling baru (`created_at` desc).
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

  /// Mengambil daftar kos milik pemilik tertentu berdasarkan [userId],
  /// diurutkan dari yang paling baru (`created_at` desc).
  Future<List<Kos>> getMyKos(String userId) async {
    final rows = await _supabase
        .from('kos')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return rows.map(Kos.fromJson).toList();
  }

  /// Menyimpan kos baru ke database dan mengembalikan objek [Kos] yang
  /// telah disimpan (termasuk `id`, `created_at`, `updated_at` dari server).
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
  }) async {
    final data = <String, dynamic>{
      'user_id': userId,
      'nama': nama,
      'alamat': alamat,
      'harga': harga,
      'tipe': tipe,
      'jumlah_kamar': jumlahKamar,
      'no_hp': noHp,
      'deskripsi': deskripsi,
      'fasilitas_wifi': fasilitasWifi,
      'fasilitas_ac': fasilitasAc,
      'fasilitas_kmd': fasilitasKmd,
      'fasilitas_parkir': fasilitasParkir,
      'fasilitas_kasur_lemari': fasilitasKasurLemari,
    };

    final row = await _supabase.from('kos').insert(data).select().single();

    return Kos.fromJson(row);
  }

  /// Memperbarui data kos yang sudah ada berdasarkan [id].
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
  }) async {
    final data = <String, dynamic>{
      'nama': nama,
      'alamat': alamat,
      'harga': harga,
      'tipe': tipe,
      'jumlah_kamar': jumlahKamar,
      'no_hp': noHp,
      'deskripsi': deskripsi,
      'fasilitas_wifi': fasilitasWifi,
      'fasilitas_ac': fasilitasAc,
      'fasilitas_kmd': fasilitasKmd,
      'fasilitas_parkir': fasilitasParkir,
      'fasilitas_kasur_lemari': fasilitasKasurLemari,
    };

    final row = await _supabase
        .from('kos')
        .update(data)
        .eq('id', id)
        .select()
        .single();

    return Kos.fromJson(row);
  }

  /// Menghapus kos berdasarkan [id].
  Future<void> deleteKos(String id) async {
    await _supabase.from('kos').delete().eq('id', id);
  }

  /// Memperbarui jumlah kamar kos berdasarkan [id] (PRD §3 bonus).
  Future<Kos> updateJumlahKamar(String id, int jumlahKamar) async {
    final row = await _supabase
        .from('kos')
        .update(<String, dynamic>{'jumlah_kamar': jumlahKamar})
        .eq('id', id)
        .select()
        .single();

    return Kos.fromJson(row);
  }
}
