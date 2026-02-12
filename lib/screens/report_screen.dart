import 'package:flutter/material.dart';

class ReportScreen extends StatelessWidget {
  static const routeName = '/reports';

  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan & Riwayat')),
      body: const Center(
        child: Text('Laporan per periode dan riwayat akan ditampilkan di sini'),
      ),
    );
  }
}
