import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/models/message.dart';

/// Messagerie de groupe du club.
class MessageService {
  MessageService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _messages =>
      _db.collection('messages');

  /// Les 100 derniers messages, du plus récent au plus ancien.
  Stream<List<Message>> watch() => _messages
      .orderBy('dateEnvoi', descending: true)
      .limit(100)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs) Message.fromMap(doc.id, doc.data()),
        ],
      );

  Future<void> envoyer(MembreSportif auteur, String contenu) => _messages.add(
    Message(
      id: '',
      uid: auteur.uid,
      auteurNom: auteur.nom,
      contenu: contenu,
      dateEnvoi: DateTime.now(),
    ).toMap(),
  );

  Future<void> supprimer(String id) => _messages.doc(id).delete();
}
