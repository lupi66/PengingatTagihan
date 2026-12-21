import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/bill.dart';
import 'bill_data_source.dart';

/// Tagihan disimpan di `users/{uid}/bills/{billId}` sehingga aturan keamanan
/// Firestore bisa membatasi akses hanya untuk pemilik (PRD NFR-03).
class FirestoreBillSource implements RemoteBillSource {
  FirestoreBillSource({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _db.collection('users').doc(userId).collection('bills');

  @override
  Stream<RemoteBills> watch(String userId) {
    return _col(userId)
        .snapshots(includeMetadataChanges: true)
        .map((snap) => RemoteBills(
              snap.docs.map((d) => _fromDoc(d.id, d.data())).toList(),
              fromCache: snap.metadata.isFromCache,
            ));
  }

  @override
  Future<void> upsert(Bill bill) =>
      _col(bill.userId).doc(bill.id).set(_toDoc(bill));

  @override
  Future<void> delete(String userId, String billId) =>
      _col(userId).doc(billId).delete();

  static Map<String, dynamic> _toDoc(Bill b) {
    final m = b.toMap();
    m['dueDate'] = Timestamp.fromDate(b.dueDate);
    m['paidAt'] = b.paidAt == null ? null : Timestamp.fromDate(b.paidAt!);
    m['updatedAt'] = FieldValue.serverTimestamp();
    return m;
  }

  static Bill _fromDoc(String id, Map<String, dynamic> data) {
    DateTime? toDate(Object? v) => v is Timestamp ? v.toDate() : null;
    final m = Map<String, dynamic>.of(data)
      ..['id'] = id
      ..['dueDate'] = toDate(data['dueDate']) ?? DateTime.now()
      ..['paidAt'] = toDate(data['paidAt']);
    return Bill.fromMap(m);
  }
}
