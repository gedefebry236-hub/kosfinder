import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'models/kos.dart';
import 'providers/auth_provider.dart';
import 'providers/kos_list_provider.dart';
import 'providers/my_kos_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/kos_repository.dart';
import 'screens/about_screen.dart';
import 'screens/kos_detail_screen.dart';
import 'screens/kos_form_screen.dart';
import 'screens/kos_list_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_kos_screen.dart';
import 'screens/register_screen.dart';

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
class KosFinderApp extends StatefulWidget {
  const KosFinderApp({
    super.key,
    this.kosRepository,
    this.authRepository,
    this.authProvider,
    this.myKosProvider,
    this.initialRoute = '/',
    this.navigatorObservers,
  });

  final KosRepository? kosRepository;
  final AuthRepository? authRepository;
  final AuthProvider? authProvider;
  final MyKosProvider? myKosProvider;
  final String initialRoute;
  final List<NavigatorObserver>? navigatorObservers;

  @override
  State<KosFinderApp> createState() => _KosFinderAppState();
}

class _KosFinderAppState extends State<KosFinderApp> {
  late AuthProvider _authProvider;
  bool _createdLocalAuthProvider = false;

  @override
  void initState() {
    super.initState();
    _setupAuthProvider();
  }

  void _setupAuthProvider() {
    if (widget.authProvider != null) {
      _authProvider = widget.authProvider!;
      _createdLocalAuthProvider = false;
    } else {
      _authProvider = AuthProvider(repository: widget.authRepository);
      _createdLocalAuthProvider = true;
    }
  }

  @override
  void didUpdateWidget(covariant KosFinderApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authProvider != widget.authProvider ||
        oldWidget.authRepository != widget.authRepository) {
      if (_createdLocalAuthProvider) {
        _authProvider.dispose();
      }
      _setupAuthProvider();
    }
  }

  @override
  void dispose() {
    if (_createdLocalAuthProvider) {
      _authProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<KosListProvider>(
          create: (_) => KosListProvider(repository: widget.kosRepository),
        ),
        ChangeNotifierProvider<AuthProvider>.value(
          value: _authProvider,
        ),
        if (widget.myKosProvider != null)
          ChangeNotifierProvider<MyKosProvider>.value(
            value: widget.myKosProvider!,
          )
        else
          ChangeNotifierProxyProvider<AuthProvider, MyKosProvider>(
            create: (_) => MyKosProvider(
              repository: widget.kosRepository,
              userId: _authProvider.currentUser?.id,
            ),
            update: (_, auth, myKos) {
              final provider = myKos ??
                  MyKosProvider(
                    repository: widget.kosRepository,
                    userId: auth.currentUser?.id,
                  );
              provider.syncUserId(auth.currentUser?.id);
              return provider;
            },
          ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        initialRoute: widget.initialRoute,
        navigatorObservers:
            widget.navigatorObservers ?? const <NavigatorObserver>[],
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
      case '/login':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case '/register':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case '/my-kos':
        if (!_authProvider.isAuthenticated) {
          return MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/login'),
            builder: (_) => const LoginScreen(),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _AuthGuard(
            child: MyKosScreen(),
          ),
        );
      case '/kos-form':
        if (!_authProvider.isAuthenticated) {
          return MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/login'),
            builder: (_) => const LoginScreen(),
          );
        }
        final args = settings.arguments;
        final kos = args is Kos ? args : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _AuthGuard(
            child: KosFormScreen(kos: kos),
          ),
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

/// Route guard yang memastikan pengguna terotentikasi untuk mengakses halaman terlindungi.
class _AuthGuard extends StatelessWidget {
  const _AuthGuard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    return child;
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
