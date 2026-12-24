import 'dart:async';

import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/services/auth_service.dart';

MembreSportif membreTest({String role = 'membre'}) => MembreSportif(
  uid: 'u1',
  nom: 'Test Membre',
  email: 'test@example.com',
  telephone: '12345678',
  dateAdhesion: DateTime(2026),
  role: role,
  statut: StatutMembre.actif,
);

/// Remplace Firebase dans les tests.
class FakeAuthService implements AuthService {
  final session = StreamController<String?>.broadcast();
  final profil = StreamController<MembreSportif?>.broadcast();
  Object? error;
  String? resetEmail;

  @override
  Stream<String?> get sessions => session.stream;

  @override
  Stream<MembreSportif?> watchMembre(String uid) => profil.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (error != null) throw error!;
    session.add('u1');
  }

  @override
  Future<void> createAccount({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) => signIn(email: email, password: password);

  @override
  Future<void> createProfile({
    required String name,
    required String phone,
  }) async => profil.add(membreTest());

  @override
  Future<void> updateProfile({
    required String nom,
    required String telephone,
    required NiveauSportif niveau,
    required List<String> sports,
  }) async {}

  @override
  Future<void> resetPassword(String email) async => resetEmail = email;

  @override
  Future<void> signOut() async => session.add(null);
}
