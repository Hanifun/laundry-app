# Spesifikasi Screens - Smart Laundry Multi-Client

Dokumen ini merinci daftar screens yang direkomendasikan untuk aplikasi Flutter (Owner/Admin) dan web papan informasi.

1. Splash Screen
- File: `lib/screens/splash_screen.dart` (sudah ada)
- Fungsi: Tampilan pembuka singkat, inisialisasi app

2. Info / Welcome Screen
- File: `lib/screens/info_screen.dart` (opsional)
- Fungsi: Menampilkan informasi sistem dan tombol `Pilih Laundry / Client`

3. Client Selection Screen
- File: `lib/screens/client_selection_screen.dart`
- Fungsi: Menampilkan daftar laundry/client yang terdaftar; user memilih client untuk dikelola
- Route: `/select-client`

4. Login Screen
- File: `lib/screens/login_screen.dart` (sudah ada)
- Fungsi: Autentikasi owner/admin terhadap `client_id` yang dipilih

5. Dashboard Screen
- File: `lib/screens/dashboard_screen.dart` (sudah ada)
- Fungsi: Ringkasan antrean cucian, tombol input cucian baru, quick actions (filter, laporan)

6. Input Laundry / Order Form
- File: `lib/screens/input_laundry_screen.dart` (sudah ada)
- Fungsi: Form untuk menambah record cucian: nama, layanan, berat, harga, estimasi

7. Update Status Screen (detail record)
- File: `lib/screens/laundry_detail_screen.dart` (opsional)
- Fungsi: Lihat detail transaksi dan ubah status (Diterima → Dicuci → ...)

8. Report / History Screen
- File: `lib/screens/report_screen.dart`
- Fungsi: Menampilkan riwayat dan laporan per periode; filter hari/bulan/status
- Route: `/reports`

9. Settings / Manage Client
- File: `lib/screens/settings_screen.dart`
- Fungsi: Pengaturan akun owner, data laundry, sinkronisasi, logout

10. Web Board (Papan Informasi - Read-only)
- File: `lib/screens/web_board_screen.dart` (jika menggunakan Flutter Web) atau halaman static di `web/`
- Fungsi: Menampilkan daftar cucian dan status secara publik; search & filter
- Route (web): `/board/:clientId`

Catatan implementasi
- Gunakan route named untuk tiap screen.
- Untuk cepat mulai, scaffold stateless/stateful widget sederhana dulu.
- Bila menggunakan Firestore, pertimbangkan menambahkan provider/service di `lib/services/` untuk abstraksi data.

Beritahu saya mana screens yang mau langsung saya scaffold di `lib/screens/` — saya sudah buat rencana untuk `client_selection_screen`, `web_board_screen`, `report_screen`, dan `settings_screen`.
