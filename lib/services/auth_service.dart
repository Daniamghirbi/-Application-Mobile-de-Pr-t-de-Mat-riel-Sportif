import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  static Future<bool> hasAdminRole() async {
    final user = currentUser;
    if (user == null) return false;
    final member = await _db.collection('membres').doc(user.uid).get();
    return member.data()?['role'] == 'admin';
  }

  static Future<void> createAccount({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw StateError('Compte Firebase non créé.');
    await user.updateDisplayName(name.trim());
    await _db.collection('membres').doc(user.uid).set({
      'uid': user.uid,
      'nom': name.trim(),
      'telephone': phone,
      'email': email.trim(),
      'dateAdhesion': FieldValue.serverTimestamp(),
      'role': 'membre',
      'statut': 'actif',
    });
  }

  static Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<void> signOut() => _auth.signOut();
}
