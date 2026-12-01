// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../providers/my_kos_provider.dart';

/// Halaman form untuk menambah [US07] atau mengubah [US08] data kos milik pemilik.
///
/// Menyediakan semua input field yang sesuai skema database, validasi inline,
/// pembatasan deskripsi maksimal 300 karakter [US07-AC3], serta integrasi
/// dengan [MyKosProvider] dan [AuthProvider].
class KosFormScreen extends StatefulWidget {
  const KosFormScreen({
    super.key,
    this.kos,
    this.authProvider,
    this.myKosProvider,
    this.userId,
    this.onSuccess,
  });

  /// Data kos yang akan diedit. Jika `null`, form beroperasi dalam mode tambah.
  final Kos? kos;

  /// Provider otentikasi opsional untuk pengujian atau dependency injection.
  final AuthProvider? authProvider;

  /// Provider kos pemilik opsional untuk pengujian atau dependency injection.
  final MyKosProvider? myKosProvider;

  /// ID pemilik kos opsional (berguna saat pengujian tanpa session aktif).
  final String? userId;

  /// Callback opsional saat kos berhasil disimpan atau diperbarui.
  final ValueChanged<Kos>? onSuccess;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _alamatController;
  late final TextEditingController _hargaController;
  late final TextEditingController _jumlahKamarController;
  late final TextEditingController _noHpController;
  late final TextEditingController _deskripsiController;

  String? _tipe;
  bool _fasilitasWifi = false;
  bool _fasilitasAc = false;
  bool _fasilitasKmd = false;
  bool _fasilitasParkir = false;
  bool _fasilitasKasurLemari = false;

  Kos? _editingKos;
  bool _initialized = false;
  bool _isSubmitting = false;

  /// Bernilai `true` jika form berada dalam mode ubah (edit).
  bool get isEditMode => _editingKos != null;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _alamatController = TextEditingController();
    _hargaController = TextEditingController();
    _jumlahKamarController = TextEditingController();
    _noHpController = TextEditingController();
    _deskripsiController = TextEditingController();

    if (widget.kos != null) {
      _applyKosData(widget.kos!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (_editingKos == null) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is Kos) {
          _applyKosData(args);
        }
      }
    }
  }

  void _applyKosData(Kos kos) {
    _editingKos = kos;
    _namaController.text = kos.nama;
    _alamatController.text = kos.alamat;
    _hargaController.text = kos.harga.toString();
    _tipe = kos.tipe;
    _jumlahKamarController.text = kos.jumlahKamar.toString();
    _noHpController.text = kos.noHp;
    _deskripsiController.text = kos.deskripsi ?? '';
    _fasilitasWifi = kos.fasilitasWifi;
    _fasilitasAc = kos.fasilitasAc;
    _fasilitasKmd = kos.fasilitasKmd;
    _fasilitasParkir = kos.fasilitasParkir;
    _fasilitasKasurLemari = kos.fasilitasKasurLemari;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _hargaController.dispose();
    _jumlahKamarController.dispose();
    _noHpController.dispose();
    _deskripsiController.dispose();
    super.dispose();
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

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final myKos = _tryGetMyKosProvider(context, listen: false);
    if (myKos == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Provider MyKos tidak ditemukan')),
      );
      return;
    }

    final auth = _tryGetAuthProvider(context, listen: false);
    final effectiveUserId =
        widget.userId ?? auth?.currentUser?.id ?? myKos.userId ?? '';

    final nama = _namaController.text.trim();
    final alamat = _alamatController.text.trim();
    final harga = int.tryParse(_hargaController.text.trim()) ?? 0;
    final tipe = _tipe ?? 'Campur';
    final jumlahKamar = int.tryParse(_jumlahKamarController.text.trim()) ?? 0;
    final noHp = _noHpController.text.trim();
    final deskripsiText = _deskripsiController.text.trim();
    final deskripsi = deskripsiText.isEmpty ? null : deskripsiText;

    setState(() {
      _isSubmitting = true;
    });

    try {
      Kos? savedKos;
      if (isEditMode) {
        savedKos = await myKos.updateKos(
          id: _editingKos!.id,
          nama: nama,
          alamat: alamat,
          harga: harga,
          tipe: tipe,
          jumlahKamar: jumlahKamar,
          noHp: noHp,
          deskripsi: deskripsi,
          fasilitasWifi: _fasilitasWifi,
          fasilitasAc: _fasilitasAc,
          fasilitasKmd: _fasilitasKmd,
          fasilitasParkir: _fasilitasParkir,
          fasilitasKasurLemari: _fasilitasKasurLemari,
        );
      } else {
        savedKos = await myKos.insertKos(
          userId: effectiveUserId,
          nama: nama,
          alamat: alamat,
          harga: harga,
          tipe: tipe,
          jumlahKamar: jumlahKamar,
          noHp: noHp,
          deskripsi: deskripsi,
          fasilitasWifi: _fasilitasWifi,
          fasilitasAc: _fasilitasAc,
          fasilitasKmd: _fasilitasKmd,
          fasilitasParkir: _fasilitasParkir,
          fasilitasKasurLemari: _fasilitasKasurLemari,
        );
      }

      if (!mounted) return;

      if (savedKos != null) {
        _tryGetKosListProvider(context)?.refresh();
        final successMsg = isEditMode
            ? 'Data kos berhasil diperbarui'
            : 'Kos baru berhasil disimpan';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMsg)),
        );
        if (widget.onSuccess != null) {
          widget.onSuccess!(savedKos);
        } else if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(savedKos);
        }
      } else {
        final errorMsg = myKos.errorMessage ?? 'Gagal menyimpan data kos';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Ubah Kos' : 'Tambah Kos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Field Nama Kos
              TextFormField(
                key: const Key('namaField'),
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos *',
                  hintText: 'Contoh: Kos Melati Indah',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama kos wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Alamat / Area
              TextFormField(
                key: const Key('alamatField'),
                controller: _alamatController,
                decoration: const InputDecoration(
                  labelText: 'Alamat / Area *',
                  hintText: 'Contoh: Jl. Udayana No. 11, Singaraja',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alamat wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Harga per Bulan
              TextFormField(
                key: const Key('hargaField'),
                controller: _hargaController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Harga per Bulan (Rp) *',
                  hintText: 'Contoh: 750000',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Harga wajib diisi';
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed < 0) {
                    return 'Harga harus berupa angka valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Tipe Penghuni
              DropdownButtonFormField<String>(
                key: const Key('tipeField'),
                value: _tipe,
                decoration: const InputDecoration(
                  labelText: 'Tipe Penghuni *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                hint: const Text('Pilih tipe penghuni'),
                items: const [
                  DropdownMenuItem(value: 'Putra', child: Text('Putra')),
                  DropdownMenuItem(value: 'Putri', child: Text('Putri')),
                  DropdownMenuItem(value: 'Campur', child: Text('Campur')),
                ],
                onChanged: (val) {
                  setState(() {
                    _tipe = val;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tipe penghuni wajib dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Jumlah Kamar
              TextFormField(
                key: const Key('jumlahKamarField'),
                controller: _jumlahKamarController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Jumlah Kamar *',
                  hintText: 'Contoh: 5 (isi 0 jika penuh)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.meeting_room),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Jumlah kamar wajib diisi';
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed < 0) {
                    return 'Jumlah kamar harus berupa angka valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Nomor HP
              TextFormField(
                key: const Key('noHpField'),
                controller: _noHpController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP / WhatsApp *',
                  hintText: 'Contoh: 081234567890',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nomor HP wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Deskripsi (maks 300 karakter [US07-AC3])
              TextFormField(
                key: const Key('deskripsiField'),
                controller: _deskripsiController,
                keyboardType: TextInputType.multiline,
                maxLines: 4,
                maxLength: 300,
                maxLengthEnforcement: MaxLengthEnforcement.none,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Tuliskan deskripsi mengenai kos (maksimal 300 karakter)...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value != null && value.length > 300) {
                    return 'Deskripsi maksimal 300 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Section Fasilitas
              Text(
                'Fasilitas Kos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      CheckboxListTile(
                        key: const Key('wifiCheckbox'),
                        secondary: const Icon(Icons.wifi),
                        title: const Text('WiFi'),
                        value: _fasilitasWifi,
                        controlAffinity: ListTileControlAffinity.trailing,
                        onChanged: (val) {
                          setState(() {
                            _fasilitasWifi = val ?? false;
                          });
                        },
                      ),
                      const Divider(height: 1),
                      CheckboxListTile(
                        key: const Key('acCheckbox'),
                        secondary: const Icon(Icons.ac_unit),
                        title: const Text('AC'),
                        value: _fasilitasAc,
                        controlAffinity: ListTileControlAffinity.trailing,
                        onChanged: (val) {
                          setState(() {
                            _fasilitasAc = val ?? false;
                          });
                        },
                      ),
                      const Divider(height: 1),
                      CheckboxListTile(
                        key: const Key('kmdCheckbox'),
                        secondary: const Icon(Icons.bathtub_outlined),
                        title: const Text('Kamar Mandi Dalam'),
                        value: _fasilitasKmd,
                        controlAffinity: ListTileControlAffinity.trailing,
                        onChanged: (val) {
                          setState(() {
                            _fasilitasKmd = val ?? false;
                          });
                        },
                      ),
                      const Divider(height: 1),
                      CheckboxListTile(
                        key: const Key('parkirCheckbox'),
                        secondary: const Icon(Icons.two_wheeler),
                        title: const Text('Parkir Motor'),
                        value: _fasilitasParkir,
                        controlAffinity: ListTileControlAffinity.trailing,
                        onChanged: (val) {
                          setState(() {
                            _fasilitasParkir = val ?? false;
                          });
                        },
                      ),
                      const Divider(height: 1),
                      CheckboxListTile(
                        key: const Key('kasurLemariCheckbox'),
                        secondary: const Icon(Icons.bed),
                        title: const Text('Kasur & Lemari'),
                        value: _fasilitasKasurLemari,
                        controlAffinity: ListTileControlAffinity.trailing,
                        onChanged: (val) {
                          setState(() {
                            _fasilitasKasurLemari = val ?? false;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              FilledButton(
                key: const Key('saveKosButton'),
                onPressed: _isSubmitting ? null : _handleSave,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEditMode ? 'Simpan Perubahan' : 'Simpan Kos',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
