import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

/// Halaman kelola kos milik pemilik (placeholder daftar kos + tombol logout)
/// yang memenuhi kebutuhan US10-AC1.
class MyKosScreen extends StatefulWidget {
  const MyKosScreen({
    super.key,
    this.authProvider,
    this.onLogoutSuccess,
    this.onAboutTap,
  });

  /// Provider otentikasi opsional untuk pengujian atau dependency injection.
  final AuthProvider? authProvider;

  /// Callback opsional saat logout berhasil. Default: navigasi ke `/`.
  final VoidCallback? onLogoutSuccess;

  /// Callback opsional saat tombol About ditekan. Default: navigasi ke `/about`.
  final VoidCallback? onAboutTap;

  @override
  State<MyKosScreen> createState() => _MyKosScreenState();
}

class _MyKosScreenState extends State<MyKosScreen> {
  Future<void> _handleLogout(
    BuildContext context,
    AuthProvider authProvider,
  ) async {
    await authProvider.signOut();

    if (!context.mounted) return;

    if (authProvider.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Gagal keluar akun'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    final onLogoutSuccess = widget.onLogoutSuccess;
    if (onLogoutSuccess != null) {
      onLogoutSuccess();
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  void _handleAbout(BuildContext context) {
    final onAboutTap = widget.onAboutTap;
    if (onAboutTap != null) {
      onAboutTap();
    } else {
      Navigator.of(context).pushNamed('/about');
    }
  }

  @override
  Widget build(BuildContext context) {
    final injected = widget.authProvider;
    if (injected != null) {
      return ListenableBuilder(
        listenable: injected,
        builder: (context, _) => _buildScaffold(context, injected),
      );
    }

    final provider = context.watch<AuthProvider>();
    return _buildScaffold(context, provider);
  }

  Widget _buildScaffold(BuildContext context, AuthProvider authProvider) {
    final userEmail = authProvider.currentUser?.email;
    final isLoading = authProvider.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kos Saya'),
        actions: [
          IconButton(
            key: const Key('aboutButton'),
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang Aplikasi',
            onPressed: () => _handleAbout(context),
          ),
          TextButton.icon(
            key: const Key('logoutButton'),
            onPressed:
                isLoading ? null : () => _handleLogout(context, authProvider),
            icon: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.home_work_outlined,
                size: 72,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Daftar Kos Pemilik',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Kelola kos Anda di sini. Fitur penambahan kos akan segera hadir.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                textAlign: TextAlign.center,
              ),
              if (userEmail != null && userEmail.isNotEmpty) ...[
                const SizedBox(height: 16),
                Chip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: Text(userEmail),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
