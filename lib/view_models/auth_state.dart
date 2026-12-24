import 'package:pretdematerielsportif/models/membre_sportif.dart';

enum AuthStatus { loading, signedOut, signedIn, profileMissing }

class AuthState {
  const AuthState({
    this.status = AuthStatus.loading,
    this.membre,
    this.busy = false,
    this.message,
  });

  final AuthStatus status;
  final MembreSportif? membre;

  /// Une action (connexion, inscription…) est en cours.
  final bool busy;

  /// Message ponctuel à afficher ; effacé au changement d'état suivant.
  final String? message;

  bool get isAdmin => membre?.estAdmin ?? false;
}
