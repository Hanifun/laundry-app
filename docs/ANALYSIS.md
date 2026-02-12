DOKUMEN ANALISIS PROYEK
SISTEM INFORMASI MANAJEMEN LAUNDRY MULTI-CLIENT

1. Latar Belakang
Seiring bertambahnya jumlah laundry, pencatatan manual menjadi tidak efisien dan rawan kesalahan. Dibutuhkan sistem informasi yang:
- Mengelola banyak laundry / client dalam satu aplikasi
- Memudahkan owner/admin tiap laundry mengatur dan memantau cucian
- Menyediakan papan informasi status cucian bagi pelanggan melalui web publik

2. Tujuan Sistem
- Membantu owner/admin mengelola data cucian secara digital
- Mempermudah pencatatan transaksi per client
- Menyediakan informasi status cucian secara transparan melalui web
- Mendukung banyak laundry / client dalam satu sistem terpusat

3. Ruang Lingkup
- Aplikasi Mobile (Flutter) untuk Owner/Admin
  - Halaman info sistem
  - Pemilihan laundry / client
  - Login untuk owner/admin tiap laundry
  - Dashboard: input cucian, update status, melihat laporan
- Web Umum (Read-only)
  - Pilih laundry / client
  - Lihat daftar cucian beserta status dan estimasi selesai

4. Analisis Pengguna
4.1 Owner / Admin
- Login ke laundry masing-masing
- Input data cucian dan transaksi
- Update status cucian
- Mengakses riwayat dan laporan per laundry
4.2 Pelanggan
- Tidak perlu login
- Melihat status cucian via web publik dengan memilih laundry yang diinginkan

5. Kebutuhan Fungsional
5.1 Aplikasi Mobile (Owner/Admin)
- Halaman info & onboarding singkat
- Pemilihan laundry / client
- Login aman untuk owner/admin
- Input data cucian: nama pelanggan, layanan, berat, harga (otomatis), estimasi selesai
- Alur perubahan status: Diterima → Dicuci → Disetrika → Selesai → Diambil
- Laporan/riwayat dengan filter tanggal dan status
5.2 Web Umum
- Pilih laundry / client
- Tampilkan daftar cucian (nama pelanggan opsional), layanan, berat, harga, estimasi selesai, status
- Read-only; pencarian dan filter sederhana (status, layanan, tanggal, nama)

6. Kebutuhan Non-Fungsional
- UI sederhana, responsif, mudah dipahami
- Penyimpanan data: MySQL atau Firestore (pilihan implementasi)
- Autentikasi aman untuk owner/admin
- Web publik dapat diakses tanpa login
- Skalabilitas untuk mendukung multi-client

7. Alur Sistem (Ringkas)
Mobile App (Owner/Admin):
- Buka aplikasi → info sistem → pilih laundry → login → dashboard
- Input cucian → simpan ke database → update status → sistem otomatis perbarui tampilan web
Web Umum (Pelanggan):
- Buka web → pilih laundry → lihat papan informasi daftar cucian dan status terbaru

8. Analisis Data (Skema sederhana)
- Tabel `laundry_client`:
  - `id`, `nama_laundry`, `alamat`, `owner_id`
- Tabel `laundry` (transaksi cucian):
  - `id`, `client_id` (FK ke `laundry_client`), `nama_pelanggan`, `layanan`, `tanggal_masuk`, `berat`, `harga`, `estimasi_selesai`, `status`
- Tabel `users`:
  - `id`, `client_id` (FK ke `laundry_client`), `username`, `password_hash`, `role` (Owner/Admin)

9. Teknologi yang Direkomendasikan
- Mobile App: Flutter (Android/iOS/web build opsional)
- Backend / API: Laravel (PHP) atau Firebase Cloud Functions (jika pilih Firestore)
- Database: MySQL (jika menggunakan Laravel) atau Firestore (serverless)
- Web Umum: Static site (HTML/CSS/JS) atau Flutter Web, konsumsi API/read-only dari database

10. Keamanan & Privasi
- Simpan password sebagai hash (bcrypt/argon2)
- Batasi akses API untuk operasi write (hanya Owner/Admin terautentikasi)
- Data pelanggan sensitif disimpan seminimal mungkin; tampilkan nama pelanggan sebagai opsional

11. Kesimpulan
Konsep sistem laundry multi-client ini memungkinkan beberapa laundry dikelola dari satu platform. Owner/admin memiliki akses terpisah per client, sedangkan pelanggan dapat memantau status cucian melalui web publik. Konsep ini realistis, fleksibel, dan mudah dikembangkan lebih lanjut.

Langkah selanjutnya (opsional — pilih mana yang ingin dibuat terlebih dahulu):
- Flowchart sistem lengkap (Mermaid)
- Struktur folder Flutter + daftar `screens` yang direkomendasikan
- Model data (Dart) dan logika transaksi per laundry
- Contoh UI sederhana dan implementasi web papan informasi

Jika ingin, saya akan langsung membuat `docs/FLOWCHART.md` berisi diagram alur dan melanjutkan dengan struktur folder Flutter.
