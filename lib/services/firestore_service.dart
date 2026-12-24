import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/maintenance.dart';

class FirestoreService {
  FirestoreService._();

  static final _db = FirebaseFirestore.instance;

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMaintenances() => _db
      .collection('maintenance')
      .orderBy('dateDebut', descending: true)
      .snapshots();

  static Future<void> createMaintenance({
    required String materielNom,
    required String description,
    required double? cout,
  }) async {
    final reference = _db.collection('maintenance').doc();
    final maintenance = Maintenance(
      id: reference.id,
      materielId: '',
      materielNom: materielNom.trim(),
      description: description.trim(),
      dateDebut: DateTime.now(),
      cout: cout,
    );
    await reference.set(maintenance.toMap());
  }

  static Future<void> finishMaintenance(String id) =>
      _db.collection('maintenance').doc(id).update({
        'statut': 'terminée',
        'dateFin': Timestamp.fromDate(DateTime.now()),
      });
}
