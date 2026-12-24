import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/models/maintenance.dart';

/// Suivi des réparations, réservé à l'administrateur.
class MaintenanceService {
  MaintenanceService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _maintenances =>
      _db.collection('maintenance');

  Stream<List<Maintenance>> watch() => _maintenances
      .orderBy('dateDebut', descending: true)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            Maintenance.fromMap(doc.id, doc.data()),
        ],
      );

  Future<void> creer({
    required String materielNom,
    required String description,
    double? cout,
  }) => _maintenances.add(
    Maintenance(
      id: '',
      materielId: '',
      materielNom: materielNom,
      description: description,
      dateDebut: DateTime.now(),
      cout: cout,
    ).toMap(),
  );

  Future<void> terminer(String id) => _maintenances.doc(id).update({
    'statut': 'terminée',
    'dateFin': Timestamp.fromDate(DateTime.now()),
  });
}
