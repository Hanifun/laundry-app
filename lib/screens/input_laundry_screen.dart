import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/laundry_model.dart';
import '../services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InputLaundryScreen extends StatefulWidget {
  const InputLaundryScreen({super.key});

  @override
  State<InputLaundryScreen> createState() => _InputLaundryScreenState();
}

class _InputLaundryScreenState extends State<InputLaundryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _beratCtrl = TextEditingController();
  String _layanan = 'Cuci Kering';
  bool _saving = false;
  double _harga = 0.0;

  final _pricePerKg = 5000; // contoh

  @override
  void dispose() {
    _nameCtrl.dispose();
    _beratCtrl.dispose();
    super.dispose();
  }

  void _updateHarga() {
    final berat = double.tryParse(_beratCtrl.text) ?? 0.0;
    setState(() => _harga = berat * _pricePerKg);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final user = FirebaseAuth.instance.currentUser;
    final clientId = user?.uid ?? 'default_client';
    final berat = double.tryParse(_beratCtrl.text) ?? 0.0;
    final now = DateTime.now();
    final estimasi = now.add(const Duration(days: 2));

    final record = LaundryRecord(
      clientId: clientId,
      namaPelanggan: _nameCtrl.text.trim(),
      layanan: _layanan,
      tanggalMasuk: now,
      berat: berat,
      harga: _harga,
      estimasiSelesai: estimasi,
      status: 'Diterima',
    );

    await FirestoreService().addRecord(record);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Input Cucian Baru')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nama Pelanggan'), validator: (v) => (v==null||v.trim().isEmpty)?'Nama wajib diisi':null),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _layanan,
              items: const [
                DropdownMenuItem(value: 'Cuci Kering', child: Text('Cuci Kering')),
                DropdownMenuItem(value: 'Cuci Basah', child: Text('Cuci Basah')),
                DropdownMenuItem(value: 'Setrika', child: Text('Setrika')),
              ],
              onChanged: (v) => setState(() => _layanan = v ?? _layanan),
              decoration: const InputDecoration(labelText: 'Jenis Layanan'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _beratCtrl,
              decoration: const InputDecoration(labelText: 'Berat (kg)'),
              keyboardType: TextInputType.number,
              onChanged: (_) => _updateHarga(),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) return 'Masukkan berat valid';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Estimasi selesai', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(DateFormat('dd/MM/yyyy').format(DateTime.now().add(const Duration(days:2))), style: const TextStyle(fontWeight: FontWeight.bold)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text('Perkiraan Harga', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(fmt.format(_harga), style: const TextStyle(fontWeight: FontWeight.bold)),
                ])
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving ? const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)) : const Text('Simpan Cucian'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
