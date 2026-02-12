import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/laundry_model.dart';
import '../models/client_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _records => _db.collection('laundry_records');
  CollectionReference get _clients => _db.collection('laundry_clients');
  CollectionReference get _users => _db.collection('users');

  Stream<List<LaundryRecord>> streamRecords(String clientId) {
    return _records
        .where('clientId', isEqualTo: clientId)
        .orderBy('tanggalMasuk', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => LaundryRecord.fromDoc(d)).toList());
  }

  Future<DocumentReference> addRecord(LaundryRecord record) {
    return _records.add(record.toMap());
  }

  // Clients
  Stream<List<LaundryClient>> streamClientsForOwner(String ownerId) {
    return _clients.where('ownerId', isEqualTo: ownerId).snapshots().map((snap) =>
        snap.docs.map((d) => LaundryClient.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());
  }

  Future<DocumentReference> addClient(LaundryClient client) {
    return _clients.add(client.toMap());
  }

  // Users
  Future<DocumentReference> addUser(AppUser user) {
    return _users.add(user.toMap());
  }

  Stream<AppUser?> streamUserById(String id) {
    return _users.doc(id).snapshots().map((snap) {
      if (!snap.exists) return null;
      return AppUser.fromMap(snap.id, snap.data() as Map<String, dynamic>);
    });
  }

  Future<void> updateStatus(String id, String status) {
    return _records.doc(id).update({'status': status, 'updatedAt': FieldValue.serverTimestamp()});
  }
}
