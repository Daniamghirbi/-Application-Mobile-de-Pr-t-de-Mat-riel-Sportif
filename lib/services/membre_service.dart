import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';

/// Gestion des comptes membres par l'administrateur.
class MembreService {
  MembreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<MembreSportif>> watch() => _db
      .collection('membres')
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            MembreSportif.fromMap(doc.id, doc.data()),
        ]..sort((a, b) => a.nom.toLowerCase().compareTo(b.nom.toLowerCase())),
      );

  Future<void> changerStatut(String uid, StatutMembre statut) =>
      _db.collection('membres').doc(uid).update({'statut': statut.valeur});
}
