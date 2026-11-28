import 'package:flutter/material.dart';

import '../models/kos.dart';

/// Halaman detail kos untuk pencari yang menampilkan seluruh informasi kos.
class KosDetailScreen extends StatelessWidget {
  const KosDetailScreen({
    super.key,
    required this.kos,
  });

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeFacilities = _activeFacilities(kos);
    final deskripsi = kos.deskripsi?.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kos'),
      ),
      body: SingleChildScrollView(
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
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(
                  label: kos.tipe,
                  backgroundColor: colorScheme.secondaryContainer,
                  foregroundColor: colorScheme.onSecondaryContainer,
                ),
                if (kos.isPenuh) ...[
                  const SizedBox(width: 6),
                  _StatusBadge(
                    label: 'Penuh',
                    backgroundColor: colorScheme.errorContainer,
                    foregroundColor: colorScheme.onErrorContainer,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_formatRupiah(kos.harga)} / bulan',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _DetailInfoTile(
              icon: Icons.location_on_outlined,
              label: 'Alamat / Area',
              value: kos.alamat,
            ),
            const SizedBox(height: 12),
            _DetailInfoTile(
              icon: Icons.meeting_room_outlined,
              label: 'Ketersediaan Kamar',
              value: kos.isPenuh
                  ? '0 kamar tersedia (Penuh)'
                  : '${kos.jumlahKamar} kamar tersedia',
            ),
            const SizedBox(height: 12),
            _DetailInfoTile(
              icon: Icons.phone_outlined,
              label: 'No. HP / WhatsApp Pemilik',
              value: kos.noHp,
            ),
            const Divider(height: 32),
            Text(
              'Fasilitas',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (activeFacilities.isEmpty)
              Text(
                'Tidak ada fasilitas tambahan',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: activeFacilities
                    .map((facility) => Chip(label: Text(facility)))
                    .toList(),
              ),
            const Divider(height: 32),
            Text(
              'Deskripsi',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              (deskripsi != null && deskripsi.isNotEmpty)
                  ? deskripsi
                  : 'Tidak ada deskripsi',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: (deskripsi != null && deskripsi.isNotEmpty)
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailInfoTile extends StatelessWidget {
  const _DetailInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

List<String> _activeFacilities(Kos kos) {
  final facilities = <String>[];
  if (kos.fasilitasWifi) facilities.add('WiFi');
  if (kos.fasilitasAc) facilities.add('AC');
  if (kos.fasilitasKmd) facilities.add('Kamar Mandi Dalam');
  if (kos.fasilitasParkir) facilities.add('Parkir Motor');
  if (kos.fasilitasKasurLemari) facilities.add('Kasur & Lemari');
  return facilities;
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
