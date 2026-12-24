import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/services/auth_service.dart';
import 'package:pretdematerielsportif/view_models/auth_state.dart';

export 'package:pretdematerielsportif/view_models/auth_state.dart';

/// Session de l'utilisateur : suit le compte connecté et son profil.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._service) : super(const AuthState()) {
    _sessions = _service.sessions.listen(_onSession);
  }

  final AuthService _service;
  late final StreamSubscription<String?> _sessions;
  StreamSubscription<MembreSportif?>? _profil;

  void _onSession(String? uid) {
    _profil?.cancel();
    _profil = null;
    if (uid == null) {
      emit(
        AuthState(
          status: AuthStatus.signedOut,
          busy: state.busy,
          message: state.message,
        ),
      );
      return;
    }
    emit(AuthState(busy: state.busy));
    _profil = _service
        .watchMembre(uid)
        .listen(
          (membre) => emit(
            AuthState(
              status: membre == null
                  ? AuthStatus.profileMissing
                  : AuthStatus.signedIn,
              membre: membre,
              busy: state.busy,
            ),
          ),
          onError: (Object error) => emit(
            AuthState(
              status: AuthStatus.profileMissing,
              busy: state.busy,
              message: messageFor(error),
            ),
          ),
        );
  }

  Future<void> signIn({required String email, required String password}) =>
      _run(() => _service.signIn(email: email, password: password));

  Future<void> createAccount({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) => _run(
    () => _service.createAccount(
      name: name,
      phone: phone,
      email: email,
      password: password,
    ),
  );

  Future<void> createProfile({required String name, required String phone}) =>
      _run(() => _service.createProfile(name: name, phone: phone));

  Future<void> updateProfile({
    required String nom,
    required String telephone,
    required NiveauSportif niveau,
    required List<String> sports,
  }) => _run(
    () => _service.updateProfile(
      nom: nom,
      telephone: telephone,
      niveau: niveau,
      sports: sports,
    ),
  );

  Future<void> resetPassword(String email) => _run(
    () => _service.resetPassword(email),
    success: 'Si ce compte existe, un e-mail de réinitialisation est envoyé.',
  );

  Future<void> signOut() => _run(_service.signOut);

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    if (state.busy) return;
    _emitWith(busy: true);
    String? message = success;
    try {
      await action();
    } catch (error) {
      message = messageFor(error);
    }
    if (!isClosed) _emitWith(busy: false, message: message);
  }

  void _emitWith({required bool busy, String? message}) => emit(
    AuthState(
      status: state.status,
      membre: state.membre,
      busy: busy,
      message: message,
    ),
  );

  static String messageFor(Object error) {
    if (error is MetierException) return error.message;
    if (error is! FirebaseException) return 'Une erreur est survenue : $error';
    return switch (error.code) {
      'email-already-in-use' => 'Cette adresse e-mail est déjà utilisée.',
      'invalid-email' => 'Adresse e-mail invalide.',
      'weak-password' => 'Mot de passe trop faible.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'E-mail ou mot de passe incorrect.',
      'user-disabled' => 'Ce compte a été désactivé.',
      'too-many-requests' => 'Trop de tentatives. Réessayez plus tard.',
      'network-request-failed' ||
      'unavailable' => 'Connexion Internet indisponible.',
      'operation-not-allowed' =>
        'La connexion par e-mail n’est pas activée dans Firebase.',
      'permission-denied' => 'Accès refusé par les règles Firestore.',
      _ => 'Erreur : ${error.message ?? error.code}',
    };
  }

  @override
  Future<void> close() async {
    await _sessions.cancel();
    await _profil?.cancel();
    return super.close();
  }
}
