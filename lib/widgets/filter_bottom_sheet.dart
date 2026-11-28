import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/kos_list_provider.dart';

/// Modal bottom sheet untuk memfilter daftar kos berdasarkan harga maksimal dan fasilitas.
class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    this.initialMaxPrice,
    this.initialWifi,
    this.initialAc,
    this.initialKmd,
    this.initialParkir,
    this.initialKasurLemari,
    this.onApply,
    this.onReset,
  });

  /// Nilai awal harga maksimal (opsional, default mengambil dari [KosListProvider]).
  final int? initialMaxPrice;

  /// Nilai awal filter WiFi.
  final bool? initialWifi;

  /// Nilai awal filter AC.
  final bool? initialAc;

  /// Nilai awal filter Kamar Mandi Dalam.
  final bool? initialKmd;

  /// Nilai awal filter Parkir Motor.
  final bool? initialParkir;

  /// Nilai awal filter Kasur & Lemari.
  final bool? initialKasurLemari;

  /// Callback kustom saat tombol "Terapkan" ditekan.
  final void Function({
    int? maxPrice,
    bool? wifi,
    bool? ac,
    bool? kmd,
    bool? parkir,
    bool? kasurLemari,
  })? onApply;

  /// Callback kustom saat tombol "Reset" ditekan.
  final VoidCallback? onReset;

  /// Menampilkan modal bottom sheet filter kos.
  static Future<void> show(BuildContext context) {
    final provider = context.read<KosListProvider>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangeNotifierProvider<KosListProvider>.value(
        value: provider,
        child: const FilterBottomSheet(),
      ),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late final TextEditingController _priceController;
  late bool _wifi;
  late bool _ac;
  late bool _kmd;
  late bool _parkir;
  late bool _kasurLemari;

  @override
  void initState() {
    super.initState();
    KosListProvider? provider;
    try {
      provider = context.read<KosListProvider>();
    } catch (_) {
      provider = null;
    }

    final initialPrice = widget.initialMaxPrice ?? provider?.maxPrice;
    _priceController = TextEditingController(
      text: initialPrice != null ? initialPrice.toString() : '',
    );
    _wifi = widget.initialWifi ?? provider?.wifi ?? false;
    _ac = widget.initialAc ?? provider?.ac ?? false;
    _kmd = widget.initialKmd ?? provider?.kmd ?? false;
    _parkir = widget.initialParkir ?? provider?.parkir ?? false;
    _kasurLemari = widget.initialKasurLemari ?? provider?.kasurLemari ?? false;
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  KosListProvider? _getProvider() {
    try {
      return context.read<KosListProvider>();
    } catch (_) {
      return null;
    }
  }

  void _handleReset() {
    setState(() {
      _priceController.clear();
      _wifi = false;
      _ac = false;
      _kmd = false;
      _parkir = false;
      _kasurLemari = false;
    });

    final onReset = widget.onReset;
    if (onReset != null) {
      onReset();
    } else {
      final provider = _getProvider();
      if (provider != null) {
        provider.clearFilters();
      }
    }
    Navigator.of(context).pop();
  }

  void _handleApply() {
    final priceText = _priceController.text.trim();
    final parsedPrice = priceText.isNotEmpty ? int.tryParse(priceText) : null;

    final onApply = widget.onApply;
    if (onApply != null) {
      onApply(
        maxPrice: parsedPrice,
        wifi: _wifi ? true : null,
        ac: _ac ? true : null,
        kmd: _kmd ? true : null,
        parkir: _parkir ? true : null,
        kasurLemari: _kasurLemari ? true : null,
      );
    } else {
      final provider = _getProvider();
      if (provider != null) {
        provider.fetchKos(
          area: provider.area,
          maxPrice: parsedPrice,
          wifi: _wifi ? true : null,
          ac: _ac ? true : null,
          kmd: _kmd ? true : null,
          parkir: _parkir ? true : null,
          kasurLemari: _kasurLemari ? true : null,
        );
      }
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filter Kos',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Harga Maksimal (per bulan)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('maxPriceField'),
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Harga Maksimal',
                    hintText: 'Contoh: 800000',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Fasilitas',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                CheckboxListTile(
                  key: const Key('filterWifiCheckbox'),
                  title: const Text('WiFi'),
                  value: _wifi,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (val) => setState(() => _wifi = val ?? false),
                ),
                CheckboxListTile(
                  key: const Key('filterAcCheckbox'),
                  title: const Text('AC'),
                  value: _ac,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (val) => setState(() => _ac = val ?? false),
                ),
                CheckboxListTile(
                  key: const Key('filterKmdCheckbox'),
                  title: const Text('Kamar Mandi Dalam'),
                  value: _kmd,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (val) => setState(() => _kmd = val ?? false),
                ),
                CheckboxListTile(
                  key: const Key('filterParkirCheckbox'),
                  title: const Text('Parkir Motor'),
                  value: _parkir,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (val) => setState(() => _parkir = val ?? false),
                ),
                CheckboxListTile(
                  key: const Key('filterKasurLemariCheckbox'),
                  title: const Text('Kasur & Lemari'),
                  value: _kasurLemari,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (val) =>
                      setState(() => _kasurLemari = val ?? false),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('resetFilterButton'),
                        onPressed: _handleReset,
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const Key('applyFilterButton'),
                        onPressed: _handleApply,
                        child: const Text('Terapkan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
