# Jufa Store

Aplikasi kasir Robux Android dengan antarmuka Kotlin dan Jetpack Compose, logika transaksi Rust, serta penyimpanan SQLite lokal. Proyek dimulai langsung dari direktori ini. Instalasi baru dimulai tanpa data contoh.

## Rilis 2.1.0

- Paket Android `com.jufastore.app`, kode versi `7`, Android 8.0 atau lebih baru.
- Ketuk ikon menu di tab utama untuk mencari halaman. Detail transaksi dan batch dibuka dari riwayat dan stok masing-masing.
- Visend dan Gift in Game memakai persediaan FIFO yang sama. Tagihan mengikuti pesanan dan rate. Modal mengikuti jumlah aktual yang keluar. Koreksi dibukukan pada jenis penjualan asal.
- Laporan → Laba per jenis menampilkan hasil per bulan. Penjualan dari v2.0.0 tetap tercatat sebagai penjualan Robux biasa.
- Satu APK untuk ARM64, ARMv7 dan x86-64.
- Build APK dan penandatanganan produksi melalui [GitHub Actions](.github/workflows/release_apk.yml) di repositori `Juanndnich/JufaStoreAppV3`.
- Baca [panduan rilis dan pemindahan data](docs/release.md) sebelum memperbarui HP yang sudah memiliki data.

## Struktur kode

| Lokasi | Tanggung jawab |
| --- | --- |
| android/app/src/main | Tampilan, animasi, PIN, izin Android, notifikasi dan pembaruan |
| rust/crates/domain | Perhitungan harga, alokasi biaya dan pembulatan |
| rust/crates/application | Jurnal transaksi, stok FIFO, laporan, impor dan pemulihan |
| rust/crates/storage | Skema SQLite dan salinan pengaman |
| rust/crates/bindings | Penghubung Kotlin dan Rust melalui UniFFI |
| tests/integration | Uji komunikasi Kotlin dan Rust |
| tools | Skrip pustaka native dan verifikasi APK |
| .github/workflows | Otomasi GitHub Actions |

## Cara kerja data

Rust menulis perubahan stok dan transaksi dalam satu transaksi SQLite. Token unik mencegah pencatatan ganda saat operasi yang sama diulang. Jumlah pesanan, Robux yang dikirim, tagihan, dan uang yang diterima disimpan terpisah agar selisih dan kerugian bisa ditinjau.

Pemindahan dari v1.3.1 memerlukan persetujuan pemilik. Ekspor JSON sebelum memperbarui, simpan di luar aplikasi dan hindari mencopot instalasi lama. Setelah memeriksa saldo, buat cadangan terenkripsi baru dari menu Profil.
