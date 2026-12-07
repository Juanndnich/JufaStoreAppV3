import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../controllers/settings_controller.dart';

class WebConnectionScreen extends ConsumerStatefulWidget {
  const WebConnectionScreen({super.key});

  @override
  ConsumerState<WebConnectionScreen> createState() =>
      _WebConnectionScreenState();
}

class _WebConnectionScreenState extends ConsumerState<WebConnectionScreen> {
  final _endpointCtrl = TextEditingController();
  final _pairingCtrl = TextEditingController();
  bool _testing = false;
  bool _webOrderNotif = true;
  bool _autoDeduct = true;
  bool _syncStock = true;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(preferencesServiceProvider);
    _endpointCtrl.text = prefs.apiEndpoint;
    _webOrderNotif = prefs.isWebOrderNotifEnabled;
    _autoDeduct = prefs.isAutoDeductWebStock;
    _syncStock = prefs.isSyncStockToWeb;
    _loadPairingCode();
  }

  Future<void> _loadPairingCode() async {
    final code = await ref.read(secureStorageServiceProvider).getPairingCode();
    if (mounted && code != null) {
      _pairingCtrl.text = code;
    }
  }

  @override
  void dispose() {
    _endpointCtrl.dispose();
    _pairingCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final prefs = ref.read(preferencesServiceProvider);
    await prefs.setApiEndpoint(_endpointCtrl.text);
    await prefs.setWebOrderNotifEnabled(_webOrderNotif);
    await prefs.setAutoDeductWebStock(_autoDeduct);
    await prefs.setSyncStockToWeb(_syncStock);
    await ref
        .read(secureStorageServiceProvider)
        .savePairingCode(_pairingCtrl.text.trim());
    if (!mounted) return;
    await DarkAlertDialog.showMessage(
      context,
      title: 'Koneksi Web Disimpan',
      message: 'Pengaturan integrasi website berhasil disimpan.',
      tone: AlertTone.success,
    );
  }

  Future<void> _testConnection() async {
    final raw = _endpointCtrl.text.trim();
    if (raw.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Endpoint Kosong',
        message: 'Isi API Endpoint Website terlebih dahulu.',
        tone: AlertTone.warning,
      );
      return;
    }
    setState(() => _testing = true);
    try {
      final url = raw.startsWith('http') ? raw : 'https://$raw';
      final pairing = _pairingCtrl.text.trim();
      await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 6),
          receiveTimeout: const Duration(seconds: 6),
        ),
      ).get<dynamic>(
        url,
        options: Options(
          headers:
              pairing.isNotEmpty
                  ? {'X-Pairing-Code': pairing, 'Accept': 'application/json'}
                  : {'Accept': 'application/json'},
        ),
      );
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Koneksi Berhasil',
        message: 'Endpoint website dapat dijangkau dengan baik.',
        tone: AlertTone.success,
      );
    } catch (_) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Tidak Dapat Terhubung',
        message: 'Periksa kembali alamat API Endpoint atau koneksi internet.',
        tone: AlertTone.warning,
      );
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final webEnabled = ref.watch(webIntegrationEnabledProvider);
    final prefs = ref.watch(preferencesServiceProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Koneksi Website'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: GestureDetector(
                onTap: _save,
                child: const MicroBadge(label: 'Simpan'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            SurfaceCard(
              borderColor: webEnabled ? context.accentBorder : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceInput,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Aktifkan Integrasi Website',
                                style: AppTypography.bodyMedium,
                              ),
                              Text(
                                'Matikan jika hanya pakai aplikasi mandiri',
                                style: AppTypography.micro,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: webEnabled,
                          onChanged: (v) async {
                            await prefs.setWebIntegrationEnabled(v);
                            ref
                                .read(webIntegrationEnabledProvider.notifier)
                                .state = v;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pengaturan ini terpisah dari aplikasi inti. Jika dimatikan, menu Pesanan Web disembunyikan dan aplikasi berjalan 100% standalone.',
                    style: AppTypography.micro,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kredensial Pairing POS',
                        style: AppTypography.cardHeading,
                      ),
                      MicroBadge(
                        label: webEnabled ? 'Aktif' : 'Nonaktif',
                        tone:
                            webEnabled
                                ? MicroBadgeTone.lime
                                : MicroBadgeTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'API Endpoint Website',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _endpointCtrl,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: api.jufastore.com/v1',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Kode Pairing POS (dari Web Admin)',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pairingCtrl,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan kode pairing',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _testing ? 'Menguji koneksi...' : 'Siap dihubungkan',
                        style: AppTypography.micro,
                      ),
                      GestureDetector(
                        onTap: _testing ? null : _testConnection,
                        child: Text(
                          'Tes Koneksi →',
                          style: AppTypography.caption.copyWith(
                            color: context.accentText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Otomatisasi Pesanan Web',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 10),
                  _OptSwitch(
                    title: 'Notifikasi Pesanan Web',
                    subtitle: 'Bunyi & pop-up saat ada order masuk',
                    value: _webOrderNotif,
                    onChanged: (v) async {
                      setState(() => _webOrderNotif = v);
                      await prefs.setWebOrderNotifEnabled(v);
                    },
                  ),
                  const SizedBox(height: 8),
                  _OptSwitch(
                    title: 'Potong Stock saat Selesai',
                    subtitle: 'Kurangi Robux setelah klik Selesai',
                    value: _autoDeduct,
                    onChanged: (v) async {
                      setState(() => _autoDeduct = v);
                      await prefs.setAutoDeductWebStock(v);
                    },
                  ),
                  const SizedBox(height: 8),
                  _OptSwitch(
                    title: 'Sinkron Sisa Stock ke Web',
                    subtitle: 'Update status ketersediaan di website',
                    value: _syncStock,
                    onChanged: (v) async {
                      setState(() => _syncStock = v);
                      await prefs.setSyncStockToWeb(v);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptSwitch extends StatelessWidget {
  const _OptSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.surfaceInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodyMedium),
                Text(subtitle, style: AppTypography.micro),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
