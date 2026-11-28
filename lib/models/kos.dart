/// Model data untuk entitas `kos` dari tabel Supabase `kos`.
class Kos {
  const Kos({
    required this.id,
    required this.userId,
    required this.nama,
    required this.alamat,
    required this.harga,
    required this.tipe,
    this.fasilitasWifi = false,
    this.fasilitasAc = false,
    this.fasilitasKmd = false,
    this.fasilitasParkir = false,
    this.fasilitasKasurLemari = false,
    required this.jumlahKamar,
    required this.noHp,
    this.deskripsi,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String nama;
  final String alamat;
  final int harga;
  final String tipe;
  final bool fasilitasWifi;
  final bool fasilitasAc;
  final bool fasilitasKmd;
  final bool fasilitasParkir;
  final bool fasilitasKasurLemari;
  final int jumlahKamar;
  final String noHp;
  final String? deskripsi;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Mengembalikan `true` jika tidak ada kamar tersedia (`jumlahKamar <= 0`).
  bool get isPenuh => jumlahKamar <= 0;

  /// Membuat instance [Kos] dari JSON row Supabase.
  factory Kos.fromJson(Map<String, dynamic> json) {
    return Kos(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      nama: json['nama'] as String,
      alamat: json['alamat'] as String,
      harga: (json['harga'] as num).toInt(),
      tipe: json['tipe'] as String,
      fasilitasWifi: (json['fasilitas_wifi'] as bool?) ?? false,
      fasilitasAc: (json['fasilitas_ac'] as bool?) ?? false,
      fasilitasKmd: (json['fasilitas_kmd'] as bool?) ?? false,
      fasilitasParkir: (json['fasilitas_parkir'] as bool?) ?? false,
      fasilitasKasurLemari: (json['fasilitas_kasur_lemari'] as bool?) ?? false,
      jumlahKamar: (json['jumlah_kamar'] as num).toInt(),
      noHp: json['no_hp'] as String,
      deskripsi: json['deskripsi'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Mengonversi instance [Kos] menjadi map JSON dengan kolom snake_case Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nama': nama,
      'alamat': alamat,
      'harga': harga,
      'tipe': tipe,
      'fasilitas_wifi': fasilitasWifi,
      'fasilitas_ac': fasilitasAc,
      'fasilitas_kmd': fasilitasKmd,
      'fasilitas_parkir': fasilitasParkir,
      'fasilitas_kasur_lemari': fasilitasKasurLemari,
      'jumlah_kamar': jumlahKamar,
      'no_hp': noHp,
      'deskripsi': deskripsi,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
