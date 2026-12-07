import 'package:drift/drift.dart' as drift;
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/premium_catalog_repository.dart';
import '../controllers/premium_catalog_controller.dart';

class PremiumCatalogScreen extends ConsumerStatefulWidget {
  const PremiumCatalogScreen({super.key});

  @override
  ConsumerState<PremiumCatalogScreen> createState() =>
      _PremiumCatalogScreenState();
}

class _PremiumCatalogScreenState extends ConsumerState<PremiumCatalogScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _copyCustomerPricelist(List<PremiumAppProduct> items) async {
    if (items.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Katalog Masih Kosong',
        message: 'Tambahkan produk aplikasi premium terlebih dahulu.',
        tone: AlertTone.warning,
      );
      return;
    }

    final store = ref.read(preferencesServiceProvider).storeName;
    final buf =
        StringBuffer()
          ..writeln('*PRICELIST APLIKASI PREMIUM — $store*')
          ..writeln('------------------------');
    for (final item in items) {
      final noteSuffix =
          (item.notes != null && item.notes!.isNotEmpty)
              ? ' (${item.notes})'
              : '';
      buf.writeln(
        '• ${item.appName} ${item.durationLabel} : ${CurrencyFormatter.rupiah(item.sellPrice)}$noteSuffix',
      );
    }
    buf
      ..writeln('------------------------')
      ..writeln('Order cepat langsung chat admin!');

    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    await DarkAlertDialog.showMessage(
      context,
      title: 'Pricelist Disalin!',
      message:
          'Daftar harga jual (tanpa harga modal supplier) sudah disalin dan siap ditempel ke WhatsApp/Story.',
      tone: AlertTone.success,
    );
  }

  Future<void> _openProductForm({PremiumAppProduct? existing}) async {
    final appCtrl = TextEditingController(text: existing?.appName ?? '');
    final durCtrl = TextEditingController(text: existing?.durationLabel ?? '');
    final buyCtrl = TextEditingController(
      text: existing != null && existing.buyPrice > 0
          ? existing.buyPrice.toString()
          : '',
    );
    final sellCtrl = TextEditingController(
      text: existing != null && existing.sellPrice > 0
          ? existing.sellPrice.toString()
          : '',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: context.surfaceCard,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setSheetState) {
              final buy = CurrencyFormatter.parseInt(buyCtrl.text);
              final sell = CurrencyFormatter.parseInt(sellCtrl.text);
              final margin = sell - buy;

              return Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  24 + MediaQuery.viewInsetsOf(ctx).bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: ctx.subtleBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        existing == null
                            ? 'Tambah Produk Reseller'
                            : 'Edit Produk Reseller',
                        style: AppTypography.cardHeading.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      const Text('Nama Aplikasi *', style: AppTypography.label),
                      const SizedBox(height: 6),
                      TextField(
                        controller: appCtrl,
                        style: AppTypography.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Netflix Private / Canva Pro',
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text('Durasi *', style: AppTypography.label),
                      const SizedBox(height: 6),
                      TextField(
                        controller: durCtrl,
                        style: AppTypography.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: 1 Bulan / 7 Hari / 1 Tahun',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Modal Supplier *',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: buyCtrl,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setSheetState(() {}),
                                  style: AppTypography.bodyMedium,
                                  decoration: const InputDecoration(
                                    hintText: '25000',
                                    prefixText: 'Rp ',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Harga Jual Anda *',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: sellCtrl,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setSheetState(() {}),
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: ctx.accentText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '35000',
                                    prefixText: 'Rp ',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: ctx.surfaceInput,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ctx.accentBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Margin / Laba per Transaksi',
                              style: AppTypography.label,
                            ),
                            Text(
                              CurrencyFormatter.rupiah(margin, showPlus: true),
                              style: AppTypography.bodyMedium.copyWith(
                                color:
                                    margin >= 0
                                        ? ctx.accentText
                                        : AppColors.dangerText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Catatan (Opsional)',
                        style: AppTypography.label,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: notesCtrl,
                        style: AppTypography.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Full garansi / Akun sharing',
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryLimeButton(
                        label:
                            existing == null
                                ? 'Simpan ke Katalog'
                                : 'Simpan Perubahan',
                        onPressed: () async {
                          final appName = appCtrl.text.trim();
                          final dur = durCtrl.text.trim();
                          final buyVal = CurrencyFormatter.parseInt(
                            buyCtrl.text,
                          );
                          final sellVal = CurrencyFormatter.parseInt(
                            sellCtrl.text,
                          );
                          if (appName.isEmpty ||
                              dur.isEmpty ||
                              sellVal <= 0 ||
                              buyVal < 0) {
                            await DarkAlertDialog.showMessage(
                              ctx,
                              title: 'Data Belum Lengkap',
                              message:
                                  'Isi Nama Aplikasi, Durasi, Harga Modal, dan Harga Jual yang valid.',
                              tone: AlertTone.warning,
                            );
                            return;
                          }
                          final repo = ref.read(
                            premiumCatalogRepositoryProvider,
                          );
                          if (existing == null) {
                            await repo.addProduct(
                              appName: appName,
                              durationLabel: dur,
                              buyPrice: buyVal,
                              sellPrice: sellVal,
                              notes: notesCtrl.text,
                            );
                          } else {
                            await repo.updateProduct(
                              existing.copyWith(
                                appName: appName,
                                durationLabel: dur,
                                buyPrice: buyVal,
                                sellPrice: sellVal,
                                notes: drift.Value(
                                  notesCtrl.text.trim().isEmpty
                                      ? null
                                      : notesCtrl.text.trim(),
                                ),
                              ),
                            );
                          }
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      appCtrl.dispose();
      durCtrl.dispose();
      buyCtrl.dispose();
      sellCtrl.dispose();
      notesCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(premiumCatalogProvider).valueOrNull ?? [];
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered =
        q.isEmpty
            ? products
            : products
                .where(
                  (p) =>
                      p.appName.toLowerCase().contains(q) ||
                      p.durationLabel.toLowerCase().contains(q) ||
                      (p.notes ?? '').toLowerCase().contains(q),
                )
                .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Katalog App Premium'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: GestureDetector(
                onTap: () {
                  UiFeedback.click();
                  _openProductForm();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: context.accentFillDecoration(borderRadius: 16),
                  child: Text(
                    '+ Tambah',
                    style: AppTypography.micro.copyWith(
                      color: context.onAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            SurfaceCard(
              borderColor: context.accentBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Pricelist Reseller',
                          style: AppTypography.cardHeading,
                        ),
                      ),
                      MicroBadge(label: '${products.length} Produk'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Simpan harga modal supplier & harga jual Anda sekali saja. Tinggal pilih cepat saat mencatat penjualan.',
                    style: AppTypography.micro,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: context.accentBg,
                        foregroundColor: context.accentText,
                        side: BorderSide(color: context.accentBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(
                        LucideIcons.copy,
                        size: 14,
                        color: context.accentText,
                      ),
                      label: Text(
                        'Salin Pricelist untuk Pembeli (Tanpa Modal)',
                        style: AppTypography.micro.copyWith(
                          color: context.accentText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => _copyCustomerPricelist(products),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: AppTypography.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Cari nama aplikasi atau durasi...',
                prefixIcon: Icon(
                  LucideIcons.search,
                  size: 16,
                  color: context.accentText,
                ),
                suffixIcon:
                    _searchCtrl.text.isNotEmpty
                        ? IconButton(
                          icon: const Icon(LucideIcons.x, size: 15),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                        : null,
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    const Icon(
                      LucideIcons.sparkles,
                      size: 32,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      products.isEmpty
                          ? 'Belum Ada Produk Katalog'
                          : 'Produk Tidak Ditemukan',
                      style: AppTypography.cardHeading,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      products.isEmpty
                          ? 'Tekan "+ Tambah" di kanan atas untuk memasukkan daftar harga supplier dan harga jual reseller Anda.'
                          : 'Coba kata kunci pencarian lain.',
                      textAlign: TextAlign.center,
                      style: AppTypography.label,
                    ),
                  ],
                ),
              )
            else
              ...filtered.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final margin = item.sellPrice - item.buyPrice;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SurfaceCard(
                        onTap: () => _openProductForm(existing: item),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.appName,
                                        style: AppTypography.cardHeading,
                                      ),
                                      Text(
                                        item.notes != null &&
                                                item.notes!.isNotEmpty
                                            ? '${item.durationLabel}  |  ${item.notes}'
                                            : item.durationLabel,
                                        style: AppTypography.micro,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                MicroBadge(
                                  label: CurrencyFormatter.rupiah(
                                    margin,
                                    showPlus: true,
                                  ),
                                  tone:
                                      margin >= 0
                                          ? MicroBadgeTone.lime
                                          : MicroBadgeTone.danger,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: context.surfaceInput,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Modal Supplier',
                                          style: AppTypography.micro,
                                        ),
                                        Text(
                                          CurrencyFormatter.rupiah(
                                            item.buyPrice,
                                          ),
                                          style: AppTypography.label.copyWith(
                                            color: context.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Harga Jual',
                                          style: AppTypography.micro,
                                        ),
                                        Text(
                                          CurrencyFormatter.rupiah(
                                            item.sellPrice,
                                          ),
                                          style: AppTypography.label.copyWith(
                                            color: context.accentText,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus',
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(6),
                                    icon: const Icon(
                                      LucideIcons.trash2,
                                      size: 16,
                                      color: AppColors.dangerText,
                                    ),
                                    onPressed: () async {
                                      final ok =
                                          await DarkAlertDialog.showConfirm(
                                            context,
                                            title: 'Hapus Produk Katalog?',
                                            message:
                                                '${item.appName} (${item.durationLabel}) akan dihapus dari katalog reseller.',
                                            tone: AlertTone.danger,
                                            confirmLabel: 'Hapus',
                                          );
                                      if (!ok || !mounted) return;
                                      await ref
                                          .read(
                                            premiumCatalogRepositoryProvider,
                                          )
                                          .deleteProduct(item.id);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                      .animate(delay: AppMotion.cardStagger * (idx % 6))
                      .fadeIn(duration: AppMotion.cardEntrance)
                      .slideY(begin: 0.04, end: 0),
                );
              }),
          ],
        ),
      ),
    );
  }
}
