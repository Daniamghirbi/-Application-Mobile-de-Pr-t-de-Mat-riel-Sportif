import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';

/// Accès à Firebase Auth et au profil `membres/{uid}`.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Uid connecté, ou `null`. Firebase conserve la session entre deux
  /// lancements : la première valeur reflète la session enregistrée.
  Stream<String?> get sessions =>
      _auth.authStateChanges().map((user) => user?.uid);

  Stream<MembreSportif?> watchMembre(String uid) =>
      _db.collection('membres').doc(uid).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : MembreSportif.fromMap(uid, data);
      });

  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> createAccount({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user!.updateDisplayName(name.trim());
    await createProfile(name: name, phone: phone);
  }

  /// Crée le profil du compte connecté. Sert aussi de rattrapage si le compte
  /// existe mais que l'écriture du profil avait échoué.
  Future<void> createProfile({
    required String name,
    required String phone,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Aucun compte connecté.');
    await _db.collection('membres').doc(user.uid).set({
      'uid': user.uid,
      'nom': name.trim(),
      'telephone': phone.trim(),
      'email': user.email ?? '',
      'dateAdhesion': FieldValue.serverTimestamp(),
      'role': 'membre',
      'statut': StatutMembre.actif.valeur,
    });
  }

  Future<void> updateProfile({
    required String nom,
    required String telephone,
    required NiveauSportif niveau,
    required List<String> sports,
  }) => _db.collection('membres').doc(_auth.currentUser!.uid).update({
    'nom': nom,
    'telephone': telephone,
    'niveauSportif': niveau.name,
    'sportsPratiques': sports,
  });

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();
}
