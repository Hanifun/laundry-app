import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ClientSelectionScreen extends StatelessWidget {
  static const routeName = '/select-client';

  const ClientSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance.collection('laundry_clients').orderBy('namaLaundry').snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Laundry / Client')),
      body: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('Belum ada laundry terdaftar'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final d = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;
              final name = d['namaLaundry'] ?? d['nama_laundry'] ?? 'Unnamed';
              final alamat = d['alamat'] ?? '-';

              return ListTile(
                title: Text(name),
                subtitle: Text(alamat),
                trailing: ElevatedButton(
                  child: const Text('Pilih'),
                  onPressed: () {
                    // Navigate to Login for this client (pass clientId & clientName)
                    Navigator.pushNamed(context, '/login', arguments: {'clientId': id, 'clientName': name});
                  },
                ),
                onTap: () {
                  Navigator.pushNamed(context, '/board', arguments: {'clientId': id, 'clientName': name});
                },
              );
            },
          );
        },
      ),
    );
  }
}

