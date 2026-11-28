/// Konfigurasi aplikasi yang diinjeksi melalui `--dart-define`.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Memvalidasi bahwa `SUPABASE_URL` dan `SUPABASE_ANON_KEY` tidak kosong.
  static void validate({
    String url = supabaseUrl,
    String anonKey = supabaseAnonKey,
  }) {
    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'SUPABASE_URL dan SUPABASE_ANON_KEY harus disediakan melalui --dart-define.',
      );
    }
  }
}
