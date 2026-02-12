class LaundryClient {
  final String? id;
  final String namaLaundry;
  final String alamat;
  final String ownerId;
  final bool approved;

  LaundryClient({this.id, required this.namaLaundry, required this.alamat, required this.ownerId, this.approved = false});

  Map<String, dynamic> toMap() => {
        'namaLaundry': namaLaundry,
        'alamat': alamat,
        'ownerId': ownerId,
        'approved': approved,
      };

  factory LaundryClient.fromMap(String id, Map<String, dynamic> data) {
    return LaundryClient(
      id: id,
      namaLaundry: data['namaLaundry'] ?? '',
      alamat: data['alamat'] ?? '',
      ownerId: data['ownerId'] ?? '',
      approved: data['approved'] == true,
    );
  }
}
