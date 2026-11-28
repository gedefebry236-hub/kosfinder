import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/screens/about_screen.dart';

void main() {
  group('AboutScreen', () {
    testWidgets('menampilkan NIM dan nama mahasiswa sesuai AGENTS.md',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AboutScreen(),
        ),
      );

      expect(find.text('Tentang Aplikasi'), findsOneWidget);
      expect(find.text('KosFinder'), findsOneWidget);
      expect(find.text('2415051009'), findsOneWidget);
      expect(find.text('Gede Febri Andrian'), findsOneWidget);
    });
  });
}
