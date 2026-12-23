import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/evenement_sportif.dart';
import '../models/maintenance.dart';
import '../models/message.dart';

class FirestoreService {
  FirestoreService._();

  static final _db = FirebaseFirestore.instance;

  static Future<void> requestLoan({required String equipmentName}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Connectez-vous pour demander un prêt.');
    final member = await _db.collection('membres').doc(user.uid).get();
    final data = member.data();
    if (data == null) throw StateError('Profil membre introuvable.');
    final now = DateTime.now();
    await _db.collection('emprunts').add({
      'membreId': user.uid,
      'membreNom': data['nom'] ?? user.displayName ?? 'Membre',
      'membreTelephone': data['telephone'] ?? '',
      'materielNom': equipmentName,
      'datePret': Timestamp.fromDate(now),
      'dateRetourPrevue': Timestamp.fromDate(now.add(const Duration(days: 7))),
      'dateRetourEffective': null,
      'statut': 'en attente',
    });
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMemberLoans() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Connectez-vous pour consulter vos prêts.');
    }
    return _db
        .collection('emprunts')
        .where('membreId', isEqualTo: user.uid)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchLoans() => _db
      .collection('emprunts')
      .orderBy('datePret', descending: true)
      .snapshots();

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMembers() =>
      _db.collection('membres').snapshots();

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

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchEvents() =>
      _db.collection('evenements').orderBy('date').snapshots();

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchEventParticipants(
    String eventId,
  ) => _db
      .collection('evenements')
      .doc(eventId)
      .collection('participants')
      .snapshots();

  static Future<void> createEvent(EvenementSportif event) =>
      _db.collection('evenements').add(event.toMap());

  static Future<void> setEventRegistration({
    required String eventId,
    required bool registered,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Connecte-toi pour participer.');
    final member = await _db.collection('membres').doc(user.uid).get();
    final participant = _db
        .collection('evenements')
        .doc(eventId)
        .collection('participants')
        .doc(user.uid);
    if (registered) {
      await participant.delete();
    } else {
      await participant.set({
        'uid': user.uid,
        'nom': member.data()?['nom'] ?? user.displayName ?? 'Membre',
        'dateInscription': FieldValue.serverTimestamp(),
      });
    }
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages() =>
      _db.collection('messages').orderBy('dateEnvoi').snapshots();

  static Future<void> sendMessage(String contenu) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Connecte-toi pour envoyer un message.');
    final member = await _db.collection('membres').doc(user.uid).get();
    await _db
        .collection('messages')
        .add(
          Message(
            id: '',
            uid: user.uid,
            auteurNom: member.data()?['nom'] ?? user.displayName ?? 'Membre',
            contenu: contenu.trim(),
            dateEnvoi: DateTime.now(),
          ).toMap(),
        );
  }

  static Future<void> updateLoanStatus({
    required String loanId,
    required String status,
  }) => _db.collection('emprunts').doc(loanId).update({'statut': status});
}
