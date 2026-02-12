import 'package:cloud_firestore/cloud_firestore.dart';

class LaundryRecord {
  final String? id;
  final String clientId;
  final String namaPelanggan;
  final String layanan;
  final DateTime tanggalMasuk;
  final double berat;
  final double harga;
  final DateTime estimasiSelesai;
  final String status;

  LaundryRecord({
    this.id,
    required this.clientId,
    required this.namaPelanggan,
    required this.layanan,
    required this.tanggalMasuk,
    required this.berat,
    required this.harga,
    required this.estimasiSelesai,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
        'namaPelanggan': namaPelanggan,
        'layanan': layanan,
        'tanggalMasuk': Timestamp.fromDate(tanggalMasuk),
        'berat': berat,
        'harga': harga,
        'estimasiSelesai': Timestamp.fromDate(estimasiSelesai),
        'status': status,
      };

  factory LaundryRecord.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LaundryRecord(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      namaPelanggan: data['namaPelanggan'] ?? '',
      layanan: data['layanan'] ?? '',
      tanggalMasuk:
          (data['tanggalMasuk'] as Timestamp?)?.toDate() ?? DateTime.now(),
      berat: (data['berat'] as num?)?.toDouble() ?? 0.0,
      harga: (data['harga'] as num?)?.toDouble() ?? 0.0,
      estimasiSelesai:
          (data['estimasiSelesai'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'Diterima',
    );
  }
}
