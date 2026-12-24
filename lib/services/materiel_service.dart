import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/models/materiel.dart';

/// Lecture et gestion de l'inventaire dans Firestore.
class MaterielService {
  MaterielService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('materiel');

  Stream<List<Materiel>> watchAll() => _collection
      .orderBy('nom')
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs) Materiel.fromMap(doc.id, doc.data()),
        ],
      );

  /// Crée la fiche si son id est vide, sinon la met à jour.
  Future<void> save(Materiel materiel) => materiel.id.isEmpty
      ? _collection.add({
          ...materiel.toMap(),
          'dateAjout': FieldValue.serverTimestamp(),
        })
      : _collection.doc(materiel.id).update(materiel.toMap());

  /// Refuse la suppression tant qu'un prêt concerne ce matériel.
  Future<void> delete(String id) async {
    final prets = await _db
        .collection('emprunts')
        .where('materielId', isEqualTo: id)
        .get();
    if (prets.docs.any(
      (d) => !Emprunt.fromMap(d.id, d.data()).statut.termine,
    )) {
      throw const MetierException(
        'Ce matériel a un prêt ou une demande en cours.',
      );
    }
    await _collection.doc(id).delete();
  }
}
