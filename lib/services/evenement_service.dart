import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/models/evenement_sportif.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';

/// Événements du club et inscriptions (`evenements/{id}/participants/{uid}`).
class EvenementService {
  EvenementService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _evenements =>
      _db.collection('evenements');

  CollectionReference<Map<String, dynamic>> _participants(String id) =>
      _evenements.doc(id).collection('participants');

  Stream<List<EvenementSportif>> watch() => _evenements
      .orderBy('date')
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            EvenementSportif.fromMap(doc.id, doc.data()),
        ],
      );

  /// Uids des membres inscrits.
  Stream<Set<String>> watchParticipants(String id) => _participants(
    id,
  ).snapshots().map((s) => s.docs.map((doc) => doc.id).toSet());

  Future<void> creer(EvenementSportif evenement) =>
      _evenements.add(evenement.toMap());

  Future<void> inscrire(String id, MembreSportif membre) =>
      _participants(id).doc(membre.uid).set({
        'uid': membre.uid,
        'nom': membre.nom,
        'dateInscription': FieldValue.serverTimestamp(),
      });

  Future<void> desinscrire(String id, String uid) =>
      _participants(id).doc(uid).delete();
}
