import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  const Message({
    required this.id,
    required this.uid,
    required this.auteurNom,
    required this.contenu,
    required this.dateEnvoi,
  });

  final String id;
  final String uid;
  final String auteurNom;
  final String contenu;
  final DateTime dateEnvoi;

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'auteurNom': auteurNom,
    'contenu': contenu,
    'dateEnvoi': Timestamp.fromDate(dateEnvoi),
  };

  factory Message.fromMap(String id, Map<String, dynamic> data) {
    final rawDate = data['dateEnvoi'];
    return Message(
      id: id,
      uid: data['uid'] as String? ?? '',
      auteurNom: data['auteurNom'] as String? ?? 'Membre',
      contenu: data['contenu'] as String? ?? '',
      dateEnvoi: rawDate is Timestamp
          ? rawDate.toDate()
          : rawDate is DateTime
          ? rawDate
          : DateTime.now(),
    );
  }
}
