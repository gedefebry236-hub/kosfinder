import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'models/kos.dart';
import 'providers/kos_list_provider.dart';
import 'repositories/kos_repository.dart';
import 'screens/about_screen.dart';
import 'screens/kos_detail_screen.dart';
import 'screens/kos_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );
  runApp(const KosFinderApp());
}

/// Root widget aplikasi KosFinder dengan konfigurasi provider dan routing.
class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    super.key,
    this.kosRepository,
    this.initialRoute = '/',
  });

  final KosRepository? kosRepository;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<KosListProvider>(
          create: (_) => KosListProvider(repository: kosRepository),
        ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        initialRoute: initialRoute,
        onGenerateRoute: _onGenerateRoute,
        onUnknownRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _RouteFallbackScreen(
            title: 'Halaman Tidak Ditemukan',
            message: 'Halaman yang diminta tidak tersedia.',
          ),
        ),
      ),
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const KosListScreen(),
        );
      case '/detail':
        final args = settings.arguments;
        if (args is Kos) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => KosDetailScreen(kos: args),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _RouteFallbackScreen(
            title: 'Detail Kos',
            message: 'Data kos tidak ditemukan.',
          ),
        );
      case '/about':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _RouteFallbackScreen(
            title: 'Halaman Tidak Ditemukan',
            message: 'Halaman yang diminta tidak tersedia.',
          ),
        );
    }
  }
}

class _RouteFallbackScreen extends StatelessWidget {
  const _RouteFallbackScreen({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
