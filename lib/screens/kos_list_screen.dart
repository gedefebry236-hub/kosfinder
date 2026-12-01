import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/kos_list_provider.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../providers/auth_provider.dart';
import '../widgets/kos_card.dart';


/// Halaman utama pencari yang menampilkan daftar semua kos tersedia,
/// mendukung pencarian area dan filter harga & fasilitas.
class KosListScreen extends StatefulWidget {
  const KosListScreen({
    super.key,
    this.onKosTap,
  });

  /// Callback opsional saat item kos diketuk; default mengarah ke `/detail`.
  final ValueChanged<Kos>? onKosTap;

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialArea = context.read<KosListProvider>().area;
    _searchController = TextEditingController(text: initialArea ?? '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<KosListProvider>();
      provider.fetchKos(
        area: provider.area,
        maxPrice: provider.maxPrice,
        wifi: provider.wifi,
        ac: provider.ac,
        kmd: provider.kmd,
        parkir: provider.parkir,
        kasurLemari: provider.kasurLemari,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    final provider = context.read<KosListProvider>();
    final trimmed = value.trim();
    provider.fetchKos(
      area: trimmed.isEmpty ? null : trimmed,
      maxPrice: provider.maxPrice,
      wifi: provider.wifi,
      ac: provider.ac,
      kmd: provider.kmd,
      parkir: provider.parkir,
      kasurLemari: provider.kasurLemari,
    );
  }

  void _openFilter() {
    FilterBottomSheet.show(context);
  }

  void _handleTap(Kos kos) {
    final onKosTap = widget.onKosTap;
    if (onKosTap != null) {
      onKosTap(kos);
      return;
    }
    Navigator.of(context).pushNamed('/detail', arguments: kos);
  }

  bool _hasActiveFilters(KosListProvider provider) {
    return provider.maxPrice != null ||
        provider.wifi == true ||
        provider.ac == true ||
        provider.kmd == true ||
        provider.parkir == true ||
        provider.kasurLemari == true;
  }

  AuthProvider? _tryGetAuthProvider(BuildContext context) {
    try {
      return context.watch<AuthProvider>();
    } catch (_) {
      return null;
    }
  }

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
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosListProvider>();
    final authProvider = _tryGetAuthProvider(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            key: const Key('filterButton'),
            icon: Badge(
              isLabelVisible: _hasActiveFilters(provider),
              child: const Icon(Icons.filter_list),
            ),
            tooltip: 'Filter',
            onPressed: _openFilter,
          ),
          if (authProvider == null || !authProvider.isAuthenticated) ...[
            IconButton(
              key: const Key('loginButton'),
              icon: const Icon(Icons.login),
              tooltip: 'Login / Register',
              onPressed: () => Navigator.of(context).pushNamed('/login'),
            ),
          ] else ...[
            IconButton(
              key: const Key('myKosButton'),
              icon: const Icon(Icons.home_filled),
              tooltip: 'Kelola Kos',
              onPressed: () => Navigator.of(context).pushNamed('/my-kos'),
            ),
            IconButton(
              key: const Key('logoutButton'),
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: authProvider.isLoading
                  ? null
                  : () => _handleLogout(context, authProvider),
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              key: const Key('searchField'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan area...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    if (value.text.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    );
                  },
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchChanged,
            ),
          ),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(KosListProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.read<KosListProvider>().refresh(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                provider.isFiltered
                    ? Icons.search_off_outlined
                    : Icons.home_work_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                provider.isFiltered
                    ? 'Kos tidak ditemukan'
                    : 'Belum ada kos tersedia',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<KosListProvider>().refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: provider.items.length,
        itemBuilder: (context, index) {
          final kos = provider.items[index];
          return KosCard(
            kos: kos,
            onTap: () => _handleTap(kos),
          );
        },
      ),
    );
  }
}
