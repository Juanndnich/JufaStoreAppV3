# AGENTS.md — Jufa Store (Flutter Android POS App)

Panduan lengkap arsitektur, desain, aturan bisnis, sistem **In-App Auto-Update (GitHub Releases)**, struktur file yang rapi, dan standar kode untuk membangun aplikasi Android **Jufa Store** menggunakan **Flutter (2026)**.

---

## 1. Ringkasan Proyek & Prinsip Utama

- **Nama Aplikasi:** `Jufa Store` (jangan gunakan `JufaPOS` atau `JufaStore` tanpa spasi pada UI aplikasi).
- **Platform Target:** Android (APK Release, dibangun & dirilis otomatis lewat **GitHub Actions → GitHub Releases**).
- **Arsitektur Data:** **Offline-First** (100% berjalan normal tanpa internet menggunakan database SQLite lokal di HP; sinkronisasi cloud & integrasi website bersifat **opsional dan terpisah**).
- **In-App Update ala Play Store:** Aplikasi mengecek rilis APK terbaru langsung dari **GitHub Releases**, mengirim **notifikasi di HP** berisi detail *"Apa yang baru"* ketika ada versi baru, serta mendukung **unduh & pasang (update) langsung di dalam aplikasi** tanpa perlu membuka browser/GitHub manual.
- **Prinsip Clean Start (WAJIB — 0 Data Dummy):**
  - Saat aplikasi pertama kali dipasang dan dibuka, **SEMUA data bernilai nol / kosong tanpa terkecuali**:
    - Profil & PIN: belum ada → masuk alur Onboarding (`POS 1` → `POS 2`).
    - Stock Robux: `0 R$` (0 batch).
    - Rate Jual: kosong / `Rp 0` (diisi sendiri oleh pengguna lewat Dashboard atau Settings).
    - **TIDAK ADA Rate Modal default** di Settings — rate beli/modal hanya diinput saat menambah/menyimpan stock Robux.
    - Omzet, Profit, Riwayat Penjualan, Penggunaan Pribadi, dan Pesanan Web: kosong semua.
  - Dilarang keras menaruh seed data / dummy data di kode produksi.

---

## 2. Referensi Desain Figma

- **File Figma:** `Jufa V3` (`fileKey: bDNu2CHT7FDk2etKqcBROf`)
- **Halaman:** `POS App` (33 layar & board terkelompok rapi dalam 6 baris berjudul di Figma, termasuk `POS 13 — Profil Discord-Style`, `POS 14 & 14B — Investor`, `POS 15 — Tampilan & Tema Aplikasi`, dan `POS 16 — Riwayat Notifikasi`).
- **Aset Ikon Aplikasi (Fancy Cartoon):** `jufa_store_app_icon_1796399464766.jpg` (dipasang sebagai Android Adaptive Icon via `flutter_launcher_icons`).

---

## 3. Design System & Token UI (Wajib Diikuti Persis)

### Color Palette (Matte Dark + Single Soft Lime)
| Token | HEX / Nilai | Kegunaan |
| :--- | :--- | :--- |
| `bgPrimary` | `#121316` | Latar belakang utama layar |
| `bgCard` | `#1B1D22` | Permukaan kartu & kontainer |
| `bgInput` | `#14161A` | Latar input form & sub-baris |
| `borderSubtle` | `#2E323A` | Garis tepi halus 1px |
| `accentLime` | `#B4F053` | CTA utama, tab aktif, angka stok/profit, progress bar |
| `accentGlow` | `#A3E635` | Efek ambient glow halus (landing/ikon) |
| `badgeLimeBg` | `rgba(180, 240, 83, 0.14)` | Latar micro-badge aktif |
| `textPrimary` | `#F3F4F6` | Judul & nilai utama |
| `textSecondary` | `#9CA3AF` | Label & subjudul |
| `textMuted` | `#6B7280` | Caption, hint input, teks pasif |
| `textOnLime` | `#111316` | Teks di atas tombol `#B4F053` |

### Warna Semantik (Status, Peringatan, Bahaya & Info)
| Status | Warna Utama | Teks / Ikon | Latar Tint | Kegunaan |
| :--- | :--- | :--- | :--- | :--- |
| **Sukses / Positif** | `#B4F053` | `#B4F053` | `rgba(180,240,83,0.14)` | Simpan berhasil, Lunas, Online, Profit |
| **Peringatan (Warning)** | `#F59E0B` | `#FBBF24` | `rgba(245,158,11,0.12)` | Pengingat jatuh tempo pinjaman, Belum Lunas, Banner Offline, Stok menipis |
| **Bahaya / Error (Danger)** | `#EF4444` | `#F87171` | `rgba(239,68,68,0.10)` | Tombol Hapus Batch/Data, Error validasi/koneksi, Dialog konfirmasi hapus |
| **Info / Sinkronisasi** | `#38BDF8` | `#7DD3FC` | `rgba(56,189,248,0.12)` | Status info netral, cek pembaruan, informasi bantuan |

### Standar Animasi & Motion Halus (100% Gratis — Flutter Native + `flutter_animate`)
Semua animasi harus terasa **halus, responsif, ringan di HP menengah, dan tidak berlebihan** (kurva utama `Curves.easeOutCubic`):
1. **Animasi Masuk Aplikasi (Splash Screen — `splash_screen.dart`):**
   - Ikon maskot **Jufa Store** muncul dengan animasi *scale (`0.88 → 1.0`) + fade (`0 → 1`) + soft lime ambient glow pulse* (`~700ms`), lalu transisi *fade* mulus ke **Onboarding (`POS 1`)**, **Lock Screen PIN (`POS 2B`)**, atau **Dashboard (`POS 3`)**.
2. **Animasi Perpindahan Menu & Halaman (`go_router` `CustomTransitionPage`):**
   - Setiap perpindahan tab BottomNavigationBar & halaman detail memakai transisi **`Fade + Subtle Slide-Up (12px)`** berdurasi `240ms` (`Curves.easeOutCubic`).
3. **Animasi Kemunculan Kartu & Daftar (Staggered Entrance):**
   - Kartu ringkasan, daftar batch stock, dan riwayat transaksi masuk secara berurutan ringan (stagger `40ms` antar item, durasi `260ms`, fade + slide `10px`).
4. **Animasi Mikro Interaksi (Tactile Feedback):**
   - Tombol CTA, kartu interaktif, dan tombol keypad PIN memiliki efek tekan halus (*scale `0.97`*, `120ms`) + `HapticFeedback.lightImpact()`.
   - Progress bar stock, progress bar unduh APK, dan bar grafik tren penjualan (`fl_chart`) beranimasi tumbuh halus (`350–450ms`).
5. **Animasi Dialog Alert & Bilah Status Internet:**
   - **Custom Dark Alert Dialog (`dark_alert_dialog.dart`):** muncul dengan animasi *scale (`0.94 → 1.0`) + fade* (`220ms`).
   - **Bilah Atas Offline/Online (`connectivity_banner.dart`):** meluncur turun halus dari atas (`SlideTransition + Fade`, `250ms`), bertahan ~3 detik, lalu meluncur naik hilang otomatis.

### Tipografi & Aturan Visual
- **Font:** **`Poppins`** di seluruh bagian aplikasi (`Regular 400`, `Medium 500`, `SemiBold 600`, `Bold 700`).
  - **WAJIB bundle file `.ttf` Poppins di `assets/fonts/`** agar font tetap tampil sempurna saat aplikasi pertama kali dibuka dalam kondisi 100% offline.
- **Skala Ukuran:**
  - Display / Angka Utama: `Bold 26–28px`
  - Page Title: `Bold 18–20px`
  - Card Heading: `SemiBold 14px`
  - Body / Input: `Medium 13px`
  - Label / Sub-Row: `Regular 12px`
  - Caption / Micro-Badge: `SemiBold 10–11px`
- **Radius & Spacing:**
  - Padding layar: `20px`
  - Card radius: `16–18px` (gap `12–14px`)
  - Input & row radius: `10–11px` (tinggi input `42px`)
  - Primary CTA pill: `22–24px` (tinggi `44–48px`)
  - Micro-badge radius: `8px`
- **Aturan Anti-Clutter:**
  - **DILARANG menggunakan status dot (`•`)** di sebelah teks status dan **DILARANG menaruh badge teks `"Baru"`** pada kartu menu meskipun fitur baru ditambahkan. Gunakan micro-badge bersih dan pemisah `|`.
  - Urutan 5 tab bottom navigation wajib **`Home | Stock | Hitung | Catat | Lainnya`**.
  - **Tema Adaptif & Custom Gradasi:** Mendukung mode `Ikuti HP (Sistem)` | `Gelap` | `Terang`, pilihan warna aksen + **input kode warna HEX custom 2 warna untuk gradasi**.
  - **Seamless Global Banner:** Banner profil (`.mp4`, `.gif`, `.webp`, `.png`, `.jpg`) dapat ditampilkan **menyatu halus tanpa garis petakan** di belakang layar aplikasi dengan slider kegelapan overlay.

---

## 4. Stack & Paket Flutter Terbaru (2026 — Bebas Kode Usang)

### Target SDK & Konvensi Modern
- **Flutter SDK:** `stable` terbaru (Dart 3.7+, Material 3 `useMaterial3: true`, Impeller default Android).
- **Android Build:** Gradle Kotlin DSL (`.kts`) + Java 17/21.
- **Anti-Deprecated Rules:**
  - Gunakan `color.withValues(alpha: ...)` — **DILARANG** `.withOpacity()`.
  - Gunakan `PopScope` — **DILARANG** `WillPopScope`.
  - Gunakan `ThemeData(useMaterial3: true)` dan `ColorScheme`.

### Daftar Dependencies (`pubspec.yaml`)
- **Database Lokal & Keamanan:**
  - `drift`, `drift_flutter`, `sqlite3_flutter_libs` (+ dev: `drift_dev`, `build_runner`) — SQLite type-safe di HP.
  - `flutter_secure_storage` + `crypto` (SHA-256) — simpan hash PIN 6 digit & Kode Pairing POS terenkripsi.
  - `shared_preferences` — simpan pengaturan ringan (Rate Jual, toggle Pajak Gamepass 30%, toggle Kunci PIN, toggle Integrasi Website, toggle Notifikasi Pembaruan).
- **State Management & Navigasi:**
  - `flutter_riverpod` — state reaktif terhubung langsung ke stream database Drift.
  - `go_router` — navigasi terstruktur (Onboarding, Lock Screen PIN, 5 Tab BottomNav, sub-halaman, deep link dari notifikasi update).
- **UI, Ikon, Animasi, Grafik & Format:**
  - Font lokal `Poppins` di `assets/fonts/`.
  - `flutter_animate` *(100% open source gratis)* + animasi bawaan Flutter (`AnimatedSwitcher`, `CustomTransitionPage`, `TweenAnimationBuilder`) — animasi splash, transisi tiap menu, dan staggered entrance halus.
  - `lucide_icons_flutter` — ikon garis minimalis sesuai Figma.
  - `fl_chart` — grafik batang Tren Penjualan.
  - `intl` — format Rupiah (`Rp 1.485.000`), Robux (`8.850 R$`), dan tanggal Indonesia (`4 Des 2026`).
  - `flutter_launcher_icons` *(dev)* — generate ikon maskot Jufa Store.
- **In-App Auto-Update & Push Notifikasi Pembaruan (GitHub Releases):**
  - `dio` — cek GitHub Releases API (`GET /repos/<owner>/<repo>/releases/latest`) & download file `.apk` dengan progress real-time (`onReceiveProgress`).
  - `package_info_plus` + `pub_semver` — membaca versi terpasang & membandingkan versi semantik (`v1.0.0` vs `v1.1.0`) secara akurat.
  - `open_filex` — memicu installer paket Android langsung setelah `.apk` selesai diunduh (dengan `FileProvider` & izin `REQUEST_INSTALL_PACKAGES`).
  - `flutter_local_notifications` — menampilkan notifikasi di status bar HP Android dengan suara kustom `res/raw/notification.wav` berisi judul versi baru + deskripsi *"Apa yang baru"*.
  - `video_player` *(100% open source gratis)* — memutar banner profil `.mp4` secara loop & muted menyatu dengan background aplikasi.
  - Pengecekan pembaruan otomatis berjalan saat aplikasi dibuka/resume & timer periodik (bebas warning KGP `workmanager`).
- **Status Koneksi, Notifikasi UI & Backup Lokal:**
  - `connectivity_plus` + `internet_connection_checker_plus` — deteksi akses internet real-time untuk **Bilah Atas Status Internet** (auto-hide ~3 detik):
    - Offline: `Anda sedang offline  |  Data disimpan lokal`
    - Kembali Online: `Terhubung ke internet  |  Siap sinkron`
  - **Custom Dark Alert Dialog (`showGeneralDialog` native Flutter)** — pengganti SweetAlert (animasi scale/fade, tema matte dark + tombol lime sesuai `POS 11`) untuk notifikasi sukses & konfirmasi aksi penting.
  - `file_picker`, `share_plus`, `path_provider` — Ekspor & Pulihkan Backup lokal (`.json`) 100% offline.
  - `url_launcher` — buka chat WhatsApp pelanggan.

---

## 5. Spesifikasi Fitur & Aturan Bisnis (Per Layar)

### A. Onboarding & Keamanan (`POS 1`, `POS 2`, `POS 2B`)
- **POS 1 (Landing):** Bersih di tengah—hanya ikon maskot, nama **Jufa Store**, deskripsi singkat, dan tombol **Mulai Sekarang**. *(Tanpa teks "Sudah punya profil? Masuk dengan PIN".)*
- **POS 2 (Buat Profil & PIN):** Input nama profil/toko + PIN 6 digit dengan keypad numerik yang dilengkapi tombol **`C` / `AC`** untuk hapus semua.
- **POS 2B (Lock Screen PIN):** Muncul saat aplikasi dibuka (jika toggle kunci PIN aktif) dengan keypad numerik + tombol `C`/`AC`.

### B. Dashboard (`POS 3`)
- Menampilkan **Total Stock Robux**, **Omzet Hari Ini**, **Profit Bersih**, **Card Rate Jual** (bisa diedit manual / dari Settings), **Pengingat Jatuh Tempo Pinjaman** (muncul otomatis jika ada batch pinjaman mendekati jatuh tempo), **Grafik Tren Penjualan** (default: Hari Ini, dengan ikon kalender untuk pilih tanggal/bulan), dan **Pesanan Masuk Web** *(hanya tampil jika toggle Integrasi Website aktif)*.
- **Tanpa tombol `+ Stock`** di Dashboard.

### C. Modul Stock — Khusus Robux (`POS 4A` – `POS 4G`)
- Memiliki 3 tab: **`Stock`**, **`Riwayat`**, **`Penggunaan`**.
- **Tambah Stock (`POS 4B`, `POS 4C`, `POS 4F`):**
  - 2 mode tab: **`Beli Stock Baru`** & **`Input Sisa Robux`**.
  - **Beli Stock Baru:** Tempat membeli (`*`), Jumlah Robux (`*`), Rate Beli (`*`), Total Uang Dikeluarkan (`*`), Tanggal Pembelian (`*` dapat diatur), Catatan (Opsional), dan **Sumber Dana (`*`)**:
    - `Dana Pribadi` — ambil dari total uang.
    - `Pinjaman` — ambil dari total uang + Tanggal Pinjam & Jatuh Tempo.
    - `Dana Gabungan` — form total uang hilang, diganti 2 form: **Uang Pribadi** & **Uang Pinjaman**, plus **Tanggal Meminjam** & **Jatuh Tempo**.
  - **Input Sisa Robux (`POS 4F`):** Jumlah Robux Tersisa (`*`), Rate Pembelian Terakhir (`*`), Tanggal Pencatatan, Sumber Dana, Catatan opsional + kartu hitung otomatis Estimasi Modal & Profit.
- **Detail Batch & Pelunasan Pinjaman (`POS 4G`):**
  - Klik batch aktif untuk melihat sisa stock, terjual, penggunaan pribadi, profit batch, rincian Dana Pribadi vs Pinjaman, tombol **`Tandai Pinjaman Lunas`**, aksi cepat `Pakai Pribadi`, dan `Hapus Batch`.
- **Riwayat Stock (`POS 4D`):** Menampilkan batch stock yang sudah **habis terjual semua** beserta Modal, Omzet, dan Profit.
- **Penggunaan Pribadi (`POS 4E`):** Tombol kanan atas `+ Catat`, input Nominal Robux & Tujuan Penggunaan → otomatis memotong stock aktif (metode **FIFO** — batch aktif tertua dipotong lebih dulu) dan masuk ke riwayat penggunaan pribadi.

### D. Catat Penjualan & Riwayat (`POS 5A`, `POS 5B`, `POS 6A`, `POS 6B`)
- Pencatatan **Robux** dan **Aplikasi Premium** dipisahkan tab-nya.
- **Penjualan Robux (`POS 5A`):** Nama Akun Roblox *(Opsional)*, Jumlah Robux (`*`), Tanggal Pembelian (dapat diatur), keterangan otomatis Harga Jual (berdasarkan Rate Jual aktif) & Keuntungan/Laba Kotor (berdasarkan rate beli batch stock aktif FIFO). **Tanpa pilihan metode pembayaran.** Otomatis memotong stock Robux aktif saat disimpan.
- **Penjualan Aplikasi Premium (`POS 5B`):** Nama Aplikasi (`*`), Durasi manual (`*`), Tanggal Pembelian (dapat diatur), Nominal Pembayaran (`*`). **Tanpa pilihan metode pembayaran.** Tidak memotong stock Robux.
- **Riwayat Penjualan (`POS 6A` & `POS 6B`):** Daftar ringkas menampilkan nama produk & nominal, dilengkapi tombol **Ekspor CSV** (untuk Excel/Google Sheets). Saat transaksi diklik, buka **`POS 6B — Detail Transaksi`** lengkap dengan tombol **Kirim Struk WA** ke pelanggan.

### E. 3 Jenis Kalkulator (`POS 6`, `POS 7`, `POS 7C`)
1. **Uang → Robux** (memiliki kolom **Rate Jual / 1 Robux** yang bisa diisi bebas untuk simulasi + rincian modal & laba kotor, tanpa toggle pajak Gamepass 30%).
2. **Robux → Uang** (memiliki kolom **Rate Jual / 1 Robux** yang bisa diisi bebas + rincian modal & laba kotor, tanpa toggle pajak Gamepass 30%).
3. **Cari Rate Jual** (input Jumlah Robux + Harga Jual → hasil menampilkan **Rate per 1 Robux** + perbandingan laba).
- Pada kalkulator **Uang → Robux** dan **Robux → Uang**, sediakan tombol **`Catat ke Penjualan`** → buka **`POS 7C — Konfirmasi Catat`** (cukup minta data minimal yang diperlukan lalu simpan ke Riwayat Penjualan & potong stock).

### F. Profil Discord-Style, Investor, Tema, Notifikasi & Menu Lainnya (`POS 8A`–`POS 16`)
- **`POS 9 — Menu Lainnya`:** Grid 2 kolom berisi 9 kartu cepat (*Profil Toko*, *Tambah Investor*, *Tampilan & Tema*, *Kalkulator*, *Riwayat*, *Backup & Sync*, *Pengaturan Web*, *Pesanan Web*, *Cek Pembaruan*) tanpa badge `"Baru"`.
- **`POS 10 — Settings POS`:** Memuat *Mode Offline & Backup Data*, *Rate Jual / 1 Robux*, *Kunci PIN*, *Integrasi Website (Opsional)*, serta kartu *Keamanan & Sistem* (*Cek Pembaruan*, *Ubah PIN*, *Kunci Aplikasi*).
- **`POS 13 — Profil Toko & Kasir (Discord-Style)`:** Banner atas menyatu tanpa petakan (`.mp4`, `.gif`, `.webp`, `.png`, `.jpg`), avatar overlapping yang mendukung **Ubah / Hapus Foto Profil** (tampil juga di header Dashboard), statistik toko, dan form edit profil.
- **`POS 14 & 14B — Investor & Pemodal`:** Total modal investor aktif, estimasi bagi hasil, daftar investor (status `Aktif` / `Segera Tempo` / `Lunas`), serta form tambah investor.
- **`POS 15 — Tampilan & Tema Aplikasi`:** Mode `Ikuti HP | Gelap | Terang`, preset warna aksen, **Gradasi Custom (input kode HEX 2 warna)**, serta kontrol Seamless Banner & kegelapan overlay.
- **`POS 16 — Riwayat Notifikasi`:** Diakses dari ikon lonceng di header Dashboard (`AppNotifications` Drift v3). Menampilkan seluruh riwayat pemberitahuan (update aplikasi, pinjaman, sistem, pesanan web) dengan tombol **`Baca Semua`**, **`Hapus Semua`** (dengan konfirmasi dialog bahaya), serta ketuk item untuk menandai dibaca & navigasi langsung.
- **`POS 10B — Backup, Restore & Sync`:** Status offline-first, statistik data lokal, Sync Cloud, dan **Ekspor Backup (`.json`) / Pulihkan File** lokal.
- **`POS 10C — Pengaturan Koneksi Web`:** Terpisah dari setting inti aplikasi — saklar utama, API Endpoint, Kode Pairing POS, Tes Koneksi, dan otomatisasi Pesanan Web.
- **`POS 12 — Pembaruan Aplikasi (In-App Update)`:**
  - Menampilkan versi terpasang vs versi terbaru dari GitHub Releases, ukuran APK, tanggal rilis, daftar **Changelog**, progress bar unduhan real-time, tombol **`Unduh & Pasang Sekarang`** (langsung memicu Android Package Installer tanpa menghapus data lokal), serta toggle **`Notifikasi Pembaruan HP`**.
  - **Alur Notifikasi Update:** Lifecycle + periodic check mengecek GitHub Releases API secara berkala saat HP online → jika versi terbaru terdeteksi dan belum pernah dinotifikasikan, kirim Android notification (`flutter_local_notifications` dengan suara `res/raw/notification.wav`) dan simpan ke riwayat `AppNotifications` → ketuk notifikasi langsung masuk ke layar `POS 12`.
- **`POS 8A & 8B — Pesanan Web`:** Hanya aktif jika integrasi web dinyalakan. Daftar pesanan bentuk kartu; klik kartu untuk detail + tombol **Chat WhatsApp** + tombol **Diproses & Selesai** (stock baru terpotong saat tombol ini ditekan).

---

## 6. Struktur Folder & Konvensi Penamaan File (WAJIB Rapi & Terstruktur)

### Aturan Penamaan File (Strict Naming Convention)
- Seluruh file Dart menggunakan **`snake_case`** yang deskriptif dan konsisten:
  - Layar / Halaman: `*_screen.dart` (contoh: `dashboard_screen.dart`, `app_update_screen.dart`)
  - Widget khusus fitur: `*_card.dart`, `*_dialog.dart`, `*_sheet.dart`, `*_widget.dart`
  - State / Controller Riverpod: `*_controller.dart` atau `*_provider.dart`
  - Repository & Sumber Data: `*_repository.dart`, `*_service.dart`, `*_dao.dart`
  - Model / Entity: `*_model.dart`, `*_entity.dart`
- Dilarang menumpuk banyak screen atau logika bisnis dalam satu file `main.dart` atau `utils.dart` yang membengkak.

### Struktur Direktori Standar
```text
appv3/
├── .github/
│   └── workflows/
│       └── release_apk.yml                 # Build APK otomatis + Publish GitHub Release
├── assets/
│   ├── fonts/
│   │   ├── Poppins-Regular.ttf
│   │   ├── Poppins-Medium.ttf
│   │   ├── Poppins-SemiBold.ttf
│   │   └── Poppins-Bold.ttf
│   └── icons/
│       └── jufa_store_icon.png             # Ikon maskot fancy cartoon
├── lib/
│   ├── main.dart                           # Entry point (init Drift, Workmanager, Notifications)
│   ├── app.dart                            # MaterialApp.router + Theme + ConnectivityBanner overlay
│   ├── core/
│   │   ├── config/
│   │   │   └── app_constants.dart          # Konstanta repo GitHub, versi, channel notif
│   │   ├── theme/
│   │   │   ├── app_colors.dart             # Token warna matte dark + soft lime + warna semantik
│   │   │   ├── app_motion.dart             # Konstanta durasi, kurva & transisi halaman halus
│   │   │   ├── app_typography.dart         # Skala teks Poppins
│   │   │   └── app_theme.dart              # ThemeData Material 3
│   │   ├── router/
│   │   │   ├── app_routes.dart             # Konstanta path rute
│   │   │   └── app_router.dart             # Konfigurasi go_router + auth/PIN guard
│   │   ├── database/
│   │   │   ├── app_database.dart           # Drift database utama
│   │   │   ├── tables/
│   │   │   │   ├── stock_batches_table.dart
│   │   │   │   ├── personal_usages_table.dart
│   │   │   │   ├── sales_transactions_table.dart
│   │   │   │   ├── web_orders_table.dart
│   │   │   │   ├── investors_table.dart
│   │   │   │   └── app_notifications_table.dart
│   │   │   └── daos/
│   │   │       ├── stock_dao.dart
│   │   │       ├── sales_dao.dart
│   │   │       ├── investor_dao.dart
│   │   │       └── notification_dao.dart
│   │   ├── services/
│   │   │   ├── connectivity_service.dart   # Pantau status offline/online real-time
│   │   │   ├── local_notification_service.dart
│   │   │   ├── secure_storage_service.dart # PIN hash & pairing code
│   │   │   └── preferences_service.dart    # Rate jual & toggle settings
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart     # Format Rp & R$
│   │   │   ├── date_formatter.dart         # Format tanggal Indonesia
│   │   │   └── pin_hasher.dart             # SHA-256 PIN hashing
│   │   └── widgets/
│   │       ├── app_bottom_nav.dart         # 5 Tab (Home, Stock, Hitung, Catat, Lainnya)
│   │       ├── connectivity_banner.dart    # Bilah atas auto-hide (Offline / Online)
│   │       ├── dark_alert_dialog.dart      # Pengganti SweetAlert (Sukses & Konfirmasi)
│   │       ├── micro_badge.dart            # Badge bersih tanpa status dot
│   │       ├── primary_lime_button.dart
│   │       └── surface_card.dart
│   └── features/
│       ├── onboarding/
│       │   ├── data/
│       │   │   └── auth_repository.dart
│       │   └── presentation/
│       │       ├── controllers/onboarding_controller.dart
│       │       ├── screens/
│       │       │   ├── splash_screen.dart              # Animasi masuk aplikasi (logo + glow)
│       │       │   ├── welcome_landing_screen.dart     # POS 1
│       │       │   ├── setup_profile_pin_screen.dart   # POS 2
│       │       │   └── pin_lock_screen.dart            # POS 2B
│       │       └── widgets/pin_keypad_widget.dart      # Keypad + tombol C/AC
│       ├── dashboard/
│       │   └── presentation/
│       │       ├── controllers/dashboard_controller.dart
│       │       ├── screens/dashboard_screen.dart       # POS 3
│       │       └── widgets/
│       │           ├── stock_summary_card.dart
│       │           ├── selling_rate_card.dart
│       │           ├── loan_reminder_card.dart
│       │           └── sales_trend_chart_card.dart
│       ├── stock/
│       │   ├── data/stock_repository.dart              # Logika FIFO & pelunasan pinjaman
│       │   ├── domain/stock_batch_model.dart
│       │   └── presentation/
│       │       ├── controllers/stock_controller.dart
│       │       ├── screens/
│       │       │   ├── stock_main_screen.dart          # POS 4A, 4D, 4E (3 tab)
│       │       │   ├── add_stock_screen.dart           # POS 4B, 4C, 4F
│       │       │   └── stock_batch_detail_screen.dart  # POS 4G
│       │       └── widgets/
│       │           ├── stock_batch_card.dart
│       │           └── personal_usage_form_card.dart
│       ├── sales/
│       │   ├── data/sales_repository.dart
│       │   ├── domain/sale_transaction_model.dart
│       │   └── presentation/
│       │       ├── controllers/sales_controller.dart
│       │       └── screens/
│       │           ├── record_sale_screen.dart         # POS 5A & 5B
│       │           ├── sales_history_screen.dart       # POS 6A
│       │           └── sale_detail_screen.dart         # POS 6B
│       ├── calculator/
│       │   └── presentation/
│       │       ├── controllers/calculator_controller.dart
│       │       └── screens/
│       │           ├── calculator_main_screen.dart     # POS 6 & POS 7 (3 mode)
│       │           └── calculator_confirm_sheet.dart   # POS 7C
│       ├── web_orders/                                 # Opsional (aktif jika toggle web ON)
│       │   ├── data/web_orders_repository.dart
│       │   └── presentation/
│       │       ├── controllers/web_orders_controller.dart
│       │       └── screens/
│       │           ├── web_orders_list_screen.dart     # POS 8A
│       │           └── web_order_detail_screen.dart    # POS 8B
│       ├── app_update/                                 # In-App Auto-Update + Push Notif
│       │   ├── data/github_release_service.dart        # Cek API & download APK + progress
│       │   ├── domain/app_release_model.dart
│       │   ├── background/update_check_worker.dart     # Workmanager background check + notif
│       │   └── presentation/
│       │       ├── controllers/app_update_controller.dart
│       │       └── screens/app_update_screen.dart      # POS 12
│       └── settings/
│           ├── data/backup_restore_service.dart        # Ekspor/Impor JSON lokal
│           └── presentation/
│               ├── controllers/settings_controller.dart
│               └── screens/
│                   ├── more_menu_screen.dart           # POS 9
│                   ├── app_settings_screen.dart        # POS 10
│                   ├── backup_sync_screen.dart         # POS 10B
│                   └── web_connection_screen.dart      # POS 10C
└── pubspec.yaml
```

---

## 7. Build APK & Auto-Release via GitHub Actions

Siapkan file `.github/workflows/release_apk.yml` agar setiap kali versi baru dirilis (push tag `v*.*.*` atau trigger manual `workflow_dispatch`), GitHub otomatis membangun dan mempublikasikan APK yang langsung terdeteksi oleh aplikasi di HP:

- **Trigger:** `push` tag `v*.*.*` (contoh: `v1.0.0`, `v1.1.0`) + `workflow_dispatch`.
- **Langkah Otomatis:**
  1. `actions/checkout@v4`
  2. `actions/setup-java@v4` (Java `17`, distribution `temurin`)
  3. `subosito/flutter-action@v2` (channel `stable`, cache aktif)
  4. `flutter pub get`
  5. `dart run build_runner build --delete-conflicting-outputs`
  6. `flutter analyze` (wajib 0 error)
  7. `flutter build apk --release` (menghasilkan `jufa-store-vX.Y.Z.apk` dengan **signing key tetap** dari GitHub Secrets agar Android bisa **update menimpa versi lama tanpa uninstall & tanpa menghapus data lokal!**)
  8. `softprops/action-gh-release@v2` → otomatis membuat **GitHub Release** berisi:
     - Tag versi (`vX.Y.Z`)
     - File `.apk` siap unduh langsung oleh aplikasi
     - Deskripsi **Release Notes / Apa yang Baru** (yang akan tampil di notifikasi HP & halaman `POS 12 — Pembaruan Aplikasi`).

> **Catatan Penting Update Android (Wajib di Setup Awal):**
> Agar APK versi baru bisa meng-update versi lama **dengan mulus tanpa hapus data** (seperti Play Store), proses build di GitHub Actions **wajib menggunakan 1 keystore tetap** (disimpan aman di GitHub Secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) serta menaikkan `version: X.Y.Z+buildNumber` di `pubspec.yaml` pada setiap rilis.
