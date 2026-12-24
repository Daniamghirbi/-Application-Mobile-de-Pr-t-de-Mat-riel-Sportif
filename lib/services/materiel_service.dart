import 'package:cloud_firestore/cloud_firestore.dart';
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

  Future<void> delete(String id) => _collection.doc(id).delete();
}
