import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../providers/my_kos_provider.dart';

/// Halaman kelola kos milik pemilik (menampilkan daftar kos milik pemilik,
/// tombol tambah kos, tombol edit, tombol hapus dengan konfirmasi dialog,
/// tombol logout, dan tombol about) sesuai US09-AC1 dan US10-AC1.
class MyKosScreen extends StatefulWidget {
  const MyKosScreen({
    super.key,
    this.authProvider,
    this.myKosProvider,
    this.onLogoutSuccess,
    this.onAboutTap,
    this.onAddTap,
    this.onEditTap,
    this.onUpdateJumlahKamar,
  });

  /// Provider otentikasi opsional untuk pengujian atau dependency injection.
  final AuthProvider? authProvider;

  /// Provider daftar kos pemilik opsional untuk pengujian atau dependency injection.
  final MyKosProvider? myKosProvider;

  /// Callback opsional saat logout berhasil. Default: navigasi ke `/`.
  final VoidCallback? onLogoutSuccess;

  /// Callback opsional saat tombol About ditekan. Default: navigasi ke `/about`.
  final VoidCallback? onAboutTap;

  /// Callback opsional saat tombol tambah ditekan. Default: navigasi ke `/kos-form`.
  final VoidCallback? onAddTap;

  /// Callback opsional saat item kos ditekan untuk diubah. Default: navigasi ke `/kos-form`.
  final ValueChanged<Kos>? onEditTap;

  /// Callback opsional saat jumlah kamar kos diubah secara cepat [T27].
  final void Function(Kos kos, int newCount)? onUpdateJumlahKamar;

  @override
  State<MyKosScreen> createState() => _MyKosScreenState();
}

class _MyKosScreenState extends State<MyKosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initialFetch();
    });
  }

  void _initialFetch() {
    final auth = _tryGetAuthProvider(context, listen: false);
    final myKos = _tryGetMyKosProvider(context, listen: false);
    if (myKos == null) return;

    final userId = auth?.currentUser?.id ?? myKos.userId;
    if (userId != null && userId.isNotEmpty) {
      if (myKos.userId != userId) {
        myKos.syncUserId(userId);
      } else if (myKos.items.isEmpty && !myKos.isLoading) {
        myKos.fetchMyKos(userId);
      }
    }
  }

  AuthProvider? _tryGetAuthProvider(BuildContext context,
      {bool listen = false}) {
    if (widget.authProvider != null) return widget.authProvider;
    try {
      return Provider.of<AuthProvider>(context, listen: listen);
    } catch (_) {
      return null;
    }
  }

  MyKosProvider? _tryGetMyKosProvider(BuildContext context,
      {bool listen = false}) {
    if (widget.myKosProvider != null) return widget.myKosProvider;
    try {
      return Provider.of<MyKosProvider>(context, listen: listen);
    } catch (_) {
      return null;
    }
  }

  KosListProvider? _tryGetKosListProvider(BuildContext context) {
    try {
      return Provider.of<KosListProvider>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  Future<void> _refresh() async {
    final auth = _tryGetAuthProvider(context, listen: false);
    final myKos = _tryGetMyKosProvider(context, listen: false);
    if (myKos == null) return;

    final userId = auth?.currentUser?.id ?? myKos.userId;
    if (userId != null && userId.isNotEmpty) {
      await myKos.fetchMyKos(userId);
    } else {
      await myKos.refresh();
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

  Future<void> _handleAddKos(BuildContext context) async {
    final onAddTap = widget.onAddTap;
    if (onAddTap != null) {
      onAddTap();
      return;
    }
    final result = await Navigator.of(context).pushNamed('/kos-form');
    if (result != null && mounted) {
      _refresh();
    }
  }

  Future<void> _handleEditKos(BuildContext context, Kos kos) async {
    final onEditTap = widget.onEditTap;
    if (onEditTap != null) {
      onEditTap(kos);
      return;
    }
    final result =
        await Navigator.of(context).pushNamed('/kos-form', arguments: kos);
    if (result != null && mounted) {
      _refresh();
    }
  }

  Future<void> _handleDeleteKos(
    BuildContext context,
    MyKosProvider myKosProvider,
    Kos kos,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kos'),
        content: Text('Apakah Anda yakin ingin menghapus "${kos.nama}"?'),
        actions: [
          TextButton(
            key: const Key('cancelDeleteButton'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirmDeleteButton'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final success = await myKosProvider.deleteKos(kos.id);
    if (!context.mounted) return;

    if (success) {
      _tryGetKosListProvider(context)?.refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kos "${kos.nama}" berhasil dihapus'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(myKosProvider.errorMessage ?? 'Gagal menghapus kos'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleUpdateJumlahKamar(
    BuildContext context,
    MyKosProvider myKosProvider,
    Kos kos,
    int newCount,
  ) async {
    if (newCount < 0) return;
    final onUpdate = widget.onUpdateJumlahKamar;
    if (onUpdate != null) {
      onUpdate(kos, newCount);
      return;
    }

    final updated = await myKosProvider.updateJumlahKamar(kos.id, newCount);
    if (!context.mounted) return;

    if (updated != null) {
      _tryGetKosListProvider(context)?.refresh();
    } else if (myKosProvider.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            myKosProvider.errorMessage ?? 'Gagal memperbarui jumlah kamar',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _showEditJumlahKamarDialog(
    BuildContext context,
    MyKosProvider myKosProvider,
    Kos kos,
  ) async {
    var inputText = kos.jumlahKamar.toString();
    final formKey = GlobalKey<FormState>();

    final newCount = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah Jumlah Kamar'),
        content: Form(
          key: formKey,
          child: TextFormField(
            key: const Key('kamarCountField'),
            initialValue: inputText,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Jumlah Kamar Tersedia',
              hintText: 'Contoh: 3',
            ),
            onChanged: (value) {
              inputText = value;
            },
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Jumlah kamar wajib diisi';
              }
              final parsed = int.tryParse(value.trim());
              if (parsed == null || parsed < 0) {
                return 'Jumlah kamar harus berupa angka ≥ 0';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            key: const Key('cancelKamarDialogButton'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('saveKamarDialogButton'),
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                final val = int.parse(inputText.trim());
                Navigator.of(dialogContext).pop(val);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newCount != null && newCount != kos.jumlahKamar && context.mounted) {
      await _handleUpdateJumlahKamar(context, myKosProvider, kos, newCount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth =
        widget.authProvider ?? _tryGetAuthProvider(context, listen: true);
    final myKos =
        widget.myKosProvider ?? _tryGetMyKosProvider(context, listen: true);

    final listenables = <Listenable>[
      if (widget.authProvider != null) widget.authProvider!,
      if (widget.myKosProvider != null) widget.myKosProvider!,
    ];

    if (listenables.isNotEmpty) {
      return ListenableBuilder(
        listenable: Listenable.merge(listenables),
        builder: (innerContext, _) {
          final effectiveAuth = widget.authProvider ??
              _tryGetAuthProvider(innerContext, listen: true);
          final effectiveMyKos = widget.myKosProvider ??
              _tryGetMyKosProvider(innerContext, listen: true);
          return _buildScaffold(innerContext, effectiveAuth, effectiveMyKos);
        },
      );
    }

    return _buildScaffold(context, auth, myKos);
  }

  Widget _buildScaffold(
    BuildContext context,
    AuthProvider? authProvider,
    MyKosProvider? myKosProvider,
  ) {
    final isAuthLoading = authProvider?.isLoading ?? false;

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
            onPressed: isAuthLoading || authProvider == null
                ? null
                : () => _handleLogout(context, authProvider),
            icon: isAuthLoading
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
      floatingActionButton: FloatingActionButton(
        key: const Key('addKosButton'),
        onPressed: () => _handleAddKos(context),
        tooltip: 'Tambah Kos',
        child: const Icon(Icons.add),
      ),
      body: _buildBody(context, authProvider, myKosProvider),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AuthProvider? authProvider,
    MyKosProvider? myKosProvider,
  ) {
    final userEmail = authProvider?.currentUser?.email;

    if (myKosProvider == null) {
      return _buildEmptyState(context, userEmail);
    }

    if (myKosProvider.isLoading && myKosProvider.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (myKosProvider.hasError && myKosProvider.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                myKosProvider.errorMessage ?? 'Gagal memuat daftar kos.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('retryButton'),
                onPressed: _refresh,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (myKosProvider.items.isEmpty) {
      return _buildEmptyState(context, userEmail);
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.only(top: 8, bottom: 88, left: 16, right: 16),
        itemCount: myKosProvider.items.length,
        itemBuilder: (context, index) {
          final kos = myKosProvider.items[index];
          return _MyKosItemCard(
            key: Key('kosCard_${kos.id}'),
            kos: kos,
            onTap: () => _handleEditKos(context, kos),
            onDelete: () => _handleDeleteKos(context, myKosProvider, kos),
            onUpdateJumlahKamar: (newCount) =>
                _handleUpdateJumlahKamar(context, myKosProvider, kos, newCount),
            onEditJumlahKamarDialog: () =>
                _showEditJumlahKamarDialog(context, myKosProvider, kos),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String? userEmail) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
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
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada kos yang terdaftar. Tekan tombol + di bawah untuk menambahkan kos baru.',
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
          ),
        ),
      ),
    );
  }
}

class _MyKosItemCard extends StatelessWidget {
  const _MyKosItemCard({
    super.key,
    required this.kos,
    required this.onTap,
    required this.onDelete,
    required this.onUpdateJumlahKamar,
    required this.onEditJumlahKamarDialog,
  });

  final Kos kos;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<int> onUpdateJumlahKamar;
  final VoidCallback onEditJumlahKamarDialog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      kos.nama,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      kos.tipe,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (kos.isPenuh) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Penuh',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      kos.alamat,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${_formatRupiah(kos.harga)} / bulan',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    kos.isPenuh ? '0 kamar' : '${kos.jumlahKamar} kamar',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    key: Key('editKosButton_${kos.id}'),
                    icon: Icon(
                      Icons.edit_outlined,
                      color: colorScheme.primary,
                    ),
                    tooltip: 'Ubah Kos',
                    onPressed: onTap,
                  ),
                  IconButton(
                    key: Key('deleteKosButton_${kos.id}'),
                    icon: Icon(
                      Icons.delete_outline,
                      color: colorScheme.error,
                    ),
                    tooltip: 'Hapus Kos',
                    onPressed: onDelete,
                  ),
                ],
              ),
              const Divider(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.meeting_room_outlined,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Ketersediaan Kamar:',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    key: Key('decrementKamarButton_${kos.id}'),
                    icon: const Icon(Icons.remove),
                    tooltip: 'Kurangi Kamar',
                    visualDensity: VisualDensity.compact,
                    onPressed: kos.jumlahKamar > 0
                        ? () => onUpdateJumlahKamar(kos.jumlahKamar - 1)
                        : null,
                  ),
                  InkWell(
                    key: Key('kamarCountButton_${kos.id}'),
                    onTap: onEditJumlahKamarDialog,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${kos.jumlahKamar}',
                        key: Key('kamarCountText_${kos.id}'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: Key('incrementKamarButton_${kos.id}'),
                    icon: const Icon(Icons.add),
                    tooltip: 'Tambah Kamar',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onUpdateJumlahKamar(kos.jumlahKamar + 1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatRupiah(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  final prefix = amount < 0 ? '-Rp ' : 'Rp ';
  return '$prefix$buffer';
}