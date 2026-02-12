import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class WebBoardScreen extends StatefulWidget {
  static const routeName = '/board';

  const WebBoardScreen({super.key});

  @override
  State<WebBoardScreen> createState() => _WebBoardScreenState();
}

class _WebBoardScreenState extends State<WebBoardScreen> {
  String? _selectedStatus = 'Semua';
  String? _selectedLayanan;
  final TextEditingController _layananController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void dispose() {
    _layananController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Query _buildQuery(String clientId) {
    Query q = FirebaseFirestore.instance.collection('laundry').where('client_id', isEqualTo: clientId);
    if (_selectedStatus != null && _selectedStatus != 'Semua') {
      q = q.where('status', isEqualTo: _selectedStatus);
    }
    if (_selectedLayanan != null && _selectedLayanan != 'Semua' && _selectedLayanan!.trim().isNotEmpty) {
      q = q.where('layanan', isEqualTo: _selectedLayanan!.trim());
    }
    if (_fromDate != null) {
      q = q.where('tanggal_masuk', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(_fromDate!.year, _fromDate!.month, _fromDate!.day)));
    }
    if (_toDate != null) {
      q = q.where('tanggal_masuk', isLessThanOrEqualTo: Timestamp.fromDate(DateTime(_toDate!.year, _toDate!.month, _toDate!.day, 23, 59, 59)));
    }
    q = q.orderBy('tanggal_masuk', descending: true);
    return q;
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final clientId = args?['clientId'] as String?;
    final clientName = args?['clientName'] as String? ?? 'Papan Informasi';

    if (clientId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Papan Informasi Laundry')),
        body: const Center(
          child: Text('Tidak ada client yang dipilih. Gunakan parameter route {clientId}.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(clientName)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        items: const [
                          'Semua',
                          'Diterima',
                          'Dicuci',
                          'Disetrika',
                          'Selesai',
                          'Diambil'
                        ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) => setState(() => _selectedStatus = v),
                        decoration: const InputDecoration(labelText: 'Status'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Cari nama pelanggan',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _searchController.clear()),
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildLayananDropdown(clientId),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _fromDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _fromDate = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Tanggal dari'),
                          child: Text(_fromDate == null ? '-' : '${_fromDate!.toLocal()}'.split(' ')[0]),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _toDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _toDate = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Tanggal sampai'),
                          child: Text(_toDate == null ? '-' : '${_toDate!.toLocal()}'.split(' ')[0]),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Reset filter tanggal',
                      icon: const Icon(Icons.calendar_clear),
                      onPressed: () => setState(() { _fromDate = null; _toDate = null; }),
                    )
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildQuery(clientId).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Terjadi error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                var docs = snapshot.data?.docs ?? [];
                final search = _searchController.text.trim().toLowerCase();
                if (search.isNotEmpty) {
                  docs = docs.where((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    final nama = (d['nama_pelanggan'] ?? '').toString().toLowerCase();
                    return nama.contains(search);
                  }).toList();
                }

                if (docs.isEmpty) {
                  return const Center(child: Text('Belum ada data cucian.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final d = docs[index].data() as Map<String, dynamic>;
                    final nama = d['nama_pelanggan'] ?? '-';
                    final layanan = d['layanan'] ?? '-';
                    final berat = d['berat']?.toString() ?? '-';
                    final harga = d['harga'] != null ? 'Rp ${d['harga']}' : '-';
                    final estimasi = d['estimasi_selesai'] ?? '-';
                    final status = d['status'] ?? '-';

                    return Card(
                      child: ListTile(
                        title: Text(nama),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Layanan: $layanan • Berat: $berat kg'),
                            Text('Estimasi: $estimasi • Harga: $harga'),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Chip(
                              label: Text(status),
                              backgroundColor: _statusColor(status),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toString().toLowerCase()) {
      case 'diterima':
        return Colors.grey.shade300;
      case 'dicuci':
        return Colors.blue.shade200;
      case 'disetrika':
        return Colors.orange.shade200;
      case 'selesai':
        return Colors.green.shade200;
      case 'diambil':
        return Colors.purple.shade200;
      default:
        return Colors.grey.shade200;
    }
  }

  Widget _buildLayananDropdown(String clientId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('laundry').where('client_id', isEqualTo: clientId).snapshots(),
      builder: (context, snap) {
        final services = <String>{};
        if (snap.hasData) {
          for (var doc in snap.data!.docs) {
            final d = doc.data() as Map<String, dynamic>;
            final v = d['layanan'];
            if (v != null) services.add(v.toString());
          }
        }

        final items = ['Semua', ...services.toList()..sort()];
        return DropdownButtonFormField<String>(
          value: _selectedLayanan ?? 'Semua',
          items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedLayanan = (v == 'Semua' ? null : v)),
          decoration: const InputDecoration(labelText: 'Layanan'),
        );
      },
    );
  }
}
