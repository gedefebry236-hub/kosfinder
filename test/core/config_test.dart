import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/config.dart';

void main() {
  group('AppConfig.validate', () {
    test('melempar StateError jika url kosong', () {
      expect(
        () => AppConfig.validate(url: '', anonKey: 'test-anon-key'),
        throwsStateError,
      );
    });

    test('melempar StateError jika anonKey kosong', () {
      expect(
        () => AppConfig.validate(
          url: 'https://example.supabase.co',
          anonKey: '',
        ),
        throwsStateError,
      );
    });

    test('berhasil jika url dan anonKey terisi', () {
      expect(
        () => AppConfig.validate(
          url: 'https://example.supabase.co',
          anonKey: 'test-anon-key',
        ),
        returnsNormally,
      );
    });
  });
}
