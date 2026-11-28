import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/kos_list_provider.dart';
import '../widgets/kos_card.dart';

/// Halaman utama pencari yang menampilkan daftar semua kos tersedia.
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<KosListProvider>().fetchKos();
    });
  }

  void _handleTap(Kos kos) {
    final onKosTap = widget.onKosTap;
    if (onKosTap != null) {
      onKosTap(kos);
      return;
    }
    Navigator.of(context).pushNamed('/detail', arguments: kos);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosListProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
      ),
      body: _buildBody(provider),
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
                onPressed: () => context.read<KosListProvider>().fetchKos(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.items.isEmpty) {
      return const Center(
        child: Text('Belum ada kos tersedia'),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<KosListProvider>().fetchKos(),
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
