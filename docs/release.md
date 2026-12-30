# Rilis dan pemindahan data Jufa Store

## Identitas produksi

| Komponen | Nilai |
| --- | --- |
| Repositori asal | Juanndnich/JufaStoreAppV3 |
| Paket | com.jufastore.app |
| Versi acuan | [v2.0.0](https://github.com/Juanndnich/JufaStoreAppV3/releases/tag/v2.0.0) dengan kode versi 6 |
| Sertifikat SHA-256 | `b5688758f2281661f8e0cea29ab025dbfb79c9f290fbad81d8caaf01fe06e3f8` |
| Versi baru | 2.1.0 dengan kode versi 7 |
| Sistem Android | API 26 ke atas, target API 36 |

Gunakan repositori asal agar aplikasi tetap mendapatkan pembaruan dari alamat yang sama. Pertahankan keempat GitHub Secrets yang sudah digunakan untuk v1.3.1, yaitu `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` dan `KEY_PASSWORD`. Jangan memasukkan keystore, kata sandi atau file signing ke Git. Sidik jari publik dipakai untuk membandingkan sertifikat. Penandatanganan memerlukan kunci privat yang sesuai.

## Membangun APK di GitHub

1. Sinkronkan isi folder proyek ke akar repositori lama, termasuk `.github/workflows/release_apk.yml`. Ganti pohon sumber Flutter lama. Pastikan hanya ada satu workflow penerbitan APK dan jangan menumpuk folder Android lama dengan yang baru.
2. Di GitHub, buka **Actions → Jufa Store Android → Run workflow** pada cabang utama. Biarkan opsi publikasi kosong untuk mendapatkan APK produksi bertanda tangan sebagai artefak. Hasil untuk versi ini bernama `jufa-store-v2.1.0.apk`, disertai file `.sha256`.
3. Periksa pemasangan di HP cadangan yang berisi salinan data v1.3.1. Ikuti daftar pemeriksaan di bawah sebelum mendistribusikan pembaruan.
4. Untuk menerbitkan, jalankan workflow yang sama pada commit yang sudah diperiksa dengan opsi publikasi aktif dan isi catatan rilis. Jalur lain adalah mendorong tag `v2.1.0` pada commit tersebut. Pilih satu jalur saja. Tag versi memicu penerbitan otomatis.
5. Untuk rilis berikutnya, naikkan `versionName` serta `versionCode` di `android/app/build.gradle.kts`. Pastikan nomor versi lebih besar dari rilis terakhir.

Build menjalankan pengujian Rust, menghasilkan penghubung UniFFI, menyiapkan tiga ABI dan menjalankan lint Android. Pull request tidak mendapat kunci penandatanganan. Workflow berhenti jika kunci tidak tersedia, sertifikat tidak sesuai, nama paket berubah, APK dapat di-debug, atau pustaka native tidak lengkap. Sebelum publikasi, workflow membandingkan tag dan kode versi dengan APK rilis terakhir.

Pemeriksaan pembaruan otomatis dijadwalkan saat aplikasi dibuka dan secara berkala tiap 12 jam jika jaringan tersedia. Pemeriksaan manual tersedia di menu Pembaruan. Aplikasi memeriksa alamat aset, ukuran, SHA-256, paket, versi, sertifikat dan dukungan prosesor. Pemasangan mengikuti konfirmasi Android.

## Menguji pembaruan dari v2.0.0 di HP

1. Catat saldo dan riwayat, lalu simpan cadangan terenkripsi dari Profil. Pastikan versi terpasang masih 2.0.0, tombol Periksa otomatis aktif dan notifikasi Jufa Store diizinkan di pengaturan Android.
2. Setelah rilis terbit, sambungkan internet lalu buka aplikasi dan masukkan PIN. Versi 2.0.0 menjadwalkan pemeriksaan saat dibuka bila pemeriksaan terakhir sudah lewat enam jam dan secara berkala tiap 12 jam. Waktu eksekusi bergantung pada Android. Untuk menguji notifikasi otomatis, tunggu pemberitahuan sebelum menekan tombol pemeriksaan manual.
3. Ketuk notifikasi. Di halaman Pembaruan v2.0.0, pilih Periksa pembaruan lalu Unduh dan pasang. Jika diminta, izinkan pemasangan dari Jufa Store, kembali dan ketuk lagi. Konfirmasi pemasangan di Android. Jangan hapus aplikasi.
4. Masuk dengan PIN yang sama. Cocokkan versi 2.1.0, stok, riwayat, profil dan modal. Uji pencarian lewat menu utama. Pembaruan ini tetap memakai database v2.0.0. Tidak perlu memulihkan cadangan jika data sudah sesuai.
5. Untuk menguji dua jenis transaksi, gunakan data uji terpisah dari toko produksi. Urutan pembelian 300 R$ × Rp100, 60 R$ × Rp70 dan 640 R$ × Rp85 menghasilkan modal Rp88.600. Catat pesanan Visend 280 R$ pada Rp150 dengan pemakaian 300 R$, lalu GIG 90 R$ pada Rp90. Harapkan saldo 610 R$, laba kotor Rp13.350 dan nilai stok Rp51.850.

## Memperbarui dari v1.3.1

1. Sebelum memperbarui, ekspor JSON dari aplikasi lama ke tempat aman di luar direktori aplikasi. Simpan data tersebut secara privat. Catat saldo stok, modal tersisa dan pinjaman untuk perbandingan.
2. Pasang APK sebagai pembaruan. **Jangan mencopot aplikasi atau menghapus penyimpanan.** Jika Android menolak pembaruan, hentikan proses dan periksa penandatanganan, versi, ruang penyimpanan serta versi Android. Android 7 masih harus menggunakan versi lama.
3. Buat PIN aplikasi baru. Ketika database lama ditemukan, pilih **Tinjau data dari HP ini** lalu konfirmasi kunci layar Android. Jika tidak ada kunci layar atau database tidak dikenali, pilih **Pulihkan dari file** dan gunakan ekspor JSON skema 4 tanpa kata sandi. Jalur impor juga tersedia dari Profil → Cadangan data sebelum transaksi pertama.
4. Bandingkan stok, jumlah aktivitas dan pinjaman pada pratinjau. Jika sesuai, masukkan PIN aplikasi baru dan pilih **Pindahkan data**. Bila ada selisih, batalkan dan simpan salinan asli. Pilihan memulai kosong akan membatasi impor setelah stok atau transaksi pertama dicatat.
5. Periksa profil, rate, saldo batch dan tanggal jatuh tempo. Lihat **Riwayat → Arsip Robux lama** lalu pilih bulan penjualan lama. Buat cadangan `.jufa` terenkripsi dan simpan kata sandinya terpisah. Verifikasi pemulihan cadangan di perangkat cadangan.

Database Drift skema 5 di `app_flutter/jufa_store_v3_db.sqlite` dibaca dalam mode baca saja. Rust memeriksa kesesuaian stok awal dengan stok tersisa, penjualan, dan penggunaan pribadi. Saldo pembukaan mengikuti urutan pembelian, modal tersisa dihitung proporsional dan utang aktif tetap tercatat meskipun stok habis. Penjualan lama berada di arsip dan tidak dijumlahkan lagi dalam laporan baru. Fitur yang sudah dihentikan tetap berada di sumber lama. Simpan ekspor JSON lengkapnya.

Pratinjau dibatalkan otomatis di tingkat database. Saat konfirmasi, aplikasi membuat salinan pengaman SQLite sebelum mengganti data baru dalam satu transaksi. Penyimpanan aktif berada di `no_backup/jufa2.sqlite`. Salinan lokal ikut hilang bila aplikasi dicopot. Aplikasi mengecualikan data privat dari pencadangan otomatis dan transfer perangkat Android. Sebelum pindah HP, simpan cadangan terenkripsi di luar aplikasi dan periksa hasil pemulihannya. Impor langsung membatasi isi baris hingga 23 MiB dan ekspor baru membatasi isi hingga 24 MiB. PIN dan kunci Android tidak ikut diekspor.

## Pemeriksaan sebelum distribusi

- Pastikan APK terpasang menimpa v1.3.1 di HP cadangan, dapat dibuka luring, dan tetap terkunci setelah aplikasi dibuka kembali.
- Pastikan membatalkan pemindahan tidak memindahkan saldo. Cocokkan angka setelah impor, termasuk batch habis dengan pinjaman dan riwayat bulan sebelumnya.
- Periksa satu penjualan dengan Robux berlebih, pembayaran kurang, pembatalan dan efeknya pada stok FIFO. Coba ekspor serta pulihkan cadangan.
- Periksa notifikasi, kunci layar, pemilih berkas dan pembaruan pada HP fisik. Instalasi bersih harus dimulai tanpa transaksi dan dengan stok nol.

Rujukan untuk pengelola rilis tersedia di [penandatanganan Android](https://developer.android.com/studio/publish/app-signing), [GitHub Secrets](https://docs.github.com/en/actions/security-for-github-actions/security-guides/using-secrets-in-github-actions) dan [GitHub CLI](https://cli.github.com/manual/gh_release_create).
