```mermaid
flowchart TD
  subgraph Mobile [Mobile App - Owner/Admin]
    A1[Mulai: Info Sistem]
    A2[Pilih Laundry / Client]
    A3[Login Owner/Admin]
    A4[Dashboard Laundry]
    A5[Input Cucian Baru]
    A6[Simpan ke Database]
    A7[Update Status Cucian]
    A8[Riwayat & Laporan]

    A1 --> A2 --> A3
    A3 -- gagal --> A3
    A3 -- sukses --> A4
    A4 --> A5 --> A6 --> A4
    A4 --> A7 --> A4
    A4 --> A8
  end

  subgraph Web [Web Umum - Pelanggan]
    B1[Mulai: Halaman Web]
    B2[Pilih Laundry / Client]
    B3[Papan Informasi Laundry]
    B4[Filter & Pencarian]
    B5[Read-only]

    B1 --> B2 --> B3
    B3 --> B4
    B3 --> B5
  end

  %% hubungan sinkronisasi
  A6 -->|Realtime / API| B3
  A7 -->|Update status| B3

```

## Keterangan singkat
- Mobile: Owner/Admin mengelola transaksi dan status; semua perubahan disimpan ke backend.
- Web: Menampilkan daftar cucian dan status terbaru dalam mode read-only; dapat dibangun sebagai static site atau Flutter Web yang membaca API/Firestore.

## Filter yang direkomendasikan pada Web
- Status (Diterima, Dicuci, Disetrika, Selesai, Diambil)
- Jenis layanan
- Tanggal masuk
- Pencarian nama pelanggan (opsional)

## Catatan
- Implementasi realtime: gunakan Firestore realtime listeners atau WebSocket/API polling saat menggunakan MySQL + API.
