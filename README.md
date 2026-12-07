# Jufa Store — Flutter Android POS App

Aplikasi Android POS **Offline-First** untuk manajemen stok Robux (FIFO), reseller Aplikasi Premium, pencatatan penjualan, kasbon/piutang, laporan laba rugi bulanan, investor, serta **In-App Auto-Update & Notifikasi Latar Belakang** via GitHub Releases.

## Fitur Utama (`v1.3.0`)
- **Notifikasi Update Latar Belakang (Android Native WorkManager):** Mengecek rilis APK terbaru di GitHub Releases setiap 15 menit secara otomatis di latar belakang meski aplikasi sedang ditutup, mengirim notifikasi ke HP dengan suara kustom, dan mengetuk notifikasi langsung membuka halaman unduh & pasang update.
- **Laporan Laba Rugi Bulanan:** Ringkasan bulanan lengkap (omzet Robux & App Premium, modal FIFO & supplier, laba bersih vs bulan lalu, bagi hasil investor, piutang belum lunas, dan kewajiban aktif), dilengkapi Bagikan Ringkasan & Ekspor CSV bulanan.
- **Pengingat Perpanjangan App Premium (Repeat Order):** Deteksi otomatis tanggal berakhir dari durasi (mis. `1 Bulan` / `30 Hari`), halaman khusus *Perpanjangan App* dengan filter `Segera Habis (H-2)`, pengingat harian, dan tombol *Follow-Up WA* 1-klik.
- **Status Pembayaran Lunas / Kasbon & DP:** Catat transaksi kasbon atau DP tanpa menu bank/e-wallet yang ramai, pantau total piutang dari Dashboard & halaman *Kasbon & Piutang*, tagih via WA, dan tandai lunas 1-klik.
- **Buka Kunci Sidik Jari (Biometrik) & PIN 6-Digit:** Mendukung `local_auth` fingerprint/face unlock langsung di Lock Screen (PIN 6-digit tetap tersedia sebagai fallback).
- **Edit Batch Stock, Riwayat Bagi Hasil Investor & Ambang Stok Kustom:** Edit detail batch aktif di `POS 4G`, catat transfer bagi hasil per investor, atur batas peringatan stok menipis di Settings, dan akses cepat *Pengaturan* langsung dari Menu Lainnya.
- **Offline-First SQLite (Drift v5) & Clean Start:** 100% berjalan tanpa internet dengan 0 data dummy, Backup & Restore `.json` v4, Katalog Reseller App Premium, Tema Adaptif + Custom HEX Gradasi Global, serta Splash Screen bermaskot asli.

## Rilis APK Otomatis (GitHub Actions)
1. Pastikan 4 Secrets keystore sudah terpasang di GitHub Repo (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`).
2. Naikkan `version: X.Y.Z+build` di `pubspec.yaml`.
3. Push ke `main` lalu push tag `vX.Y.Z` (harus cocok dengan `pubspec.yaml`).
