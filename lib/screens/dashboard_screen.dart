import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../models/laundry_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Dicuci':
        return Colors.orange;
      case 'Disetrika':
        return Colors.purple;
      case 'Selesai':
        return Colors.green;
      case 'Diambil':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final clientId = user?.uid ?? 'default_client';
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Laundry'),
        actions: [
          IconButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
              },
              icon: const Icon(Icons.logout))
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/input'),
        label: const Text('Tambah'),
        icon: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: StreamBuilder<List<LaundryRecord>>(
          stream: service.streamRecords(clientId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final records = snapshot.data ?? [];
            if (records.isEmpty) return _emptyState(context);
            return ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final r = records[i];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade50,
                      child: Text(r.namaPelanggan.isNotEmpty ? r.namaPelanggan[0].toUpperCase() : '?', style: const TextStyle(color: Colors.blue)),
                    ),
                    title: Text(r.namaPelanggan, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${r.layanan} • ${r.berat} kg'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chip(label: Text(r.status), backgroundColor: _statusColor(r.status).withOpacity(0.15), labelStyle: TextStyle(color: _statusColor(r.status))),
                        const SizedBox(height: 6),
                        Text('${r.estimasiSelesai.day}/${r.estimasiSelesai.month}', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    onTap: () => _showStatusDialog(context, r),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('Belum ada cucian', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Tekan tombol Tambah untuk memasukkan cucian baru.', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/input'), child: const Text('Tambah Cucian')),
          ],
        ),
      ),
    );
  }

  void _showStatusDialog(BuildContext context, LaundryRecord r) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Update status untuk ${r.namaPelanggan}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['Diterima', 'Dicuci', 'Disetrika', 'Selesai', 'Diambil']
                .map((s) => OutlinedButton(
                      onPressed: () async {
                        await FirestoreService().updateStatus(r.id!, s);
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: Text(s),
                    ))
                .toList(),
          ),
        ]),
      ),
    );
  }
}
