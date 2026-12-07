# Jufa Store — Flutter Android POS App

Aplikasi Android POS **Offline-First** untuk manajemen stok Robux (FIFO), reseller Aplikasi Premium, pencatatan penjualan, kalkulator rate & profit, investor, serta **In-App Auto-Update** via GitHub Releases.

## Fitur Utama (`v1.2.0`)
- **Animasi & Scroll Native Baru:** Splash Screen Reborn (orbital glow + progress + pill versi), transisi perpindahan layar & tab *zero-ghosting*, dan scroll Android native tegas (`ClampingScrollPhysics`) dengan *pull-to-refresh* di Dashboard & Pembaruan.
- **Offline-First SQLite (Drift v4):** 100% berjalan tanpa internet, Clean Start (0 data dummy), lengkap dengan Backup & Restore `.json`.
- **Stok Robux FIFO & Pinjaman:** Batch stok aktif/riwayat, sumber dana (Pribadi / Pinjaman / Gabungan), pengingat jatuh tempo otomatis, penggunaan pribadi FIFO, dan pemulihan stok otomatis saat transaksi Robux dihapus.
- **Katalog Reseller Aplikasi Premium:** Simpan pricelist modal supplier vs harga jual reseller, hitung margin otomatis, salin pricelist pembeli 1-klik (tanpa harga modal), dan isi form penjualan langsung dari katalog.
- **Riwayat Penjualan & Ekspor CSV:** Pencarian, filter kategori & periode, salin struk 1-klik, kirim struk WhatsApp, dan ekspor laporan CSV.
- **Tema Adaptif & Custom HEX Gradasi Global:** Mode Gelap / Terang / Ikuti HP, warna aksen HEX 1 & HEX 2 + tema gradasi diterapkan ke seluruh layar & grafik, serta banner profil `.mp4`/`.gif`/gambar menyatu.
- **Keamanan PIN & In-App Update:** PIN 6 digit (HMAC-SHA256 iterated) dengan route guard & auto-lock, serta pengecekan & pemasangan pembaruan APK otomatis dari GitHub Releases.

## Rilis APK Otomatis (GitHub Actions)
1. Pastikan 4 Secrets keystore sudah terpasang di GitHub Repo (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`).
2. Naikkan `version: X.Y.Z+build` di `pubspec.yaml`.
3. Push ke `main` lalu push tag `vX.Y.Z` (harus cocok dengan `pubspec.yaml`).
