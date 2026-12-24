import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pretdematerielsportif/utils/validators.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';

import 'helpers/fake_auth_service.dart';

void main() {
  late FakeAuthService service;
  late AuthCubit cubit;

  setUp(() {
    service = FakeAuthService();
    cubit = AuthCubit(service);
  });
  tearDown(() => cubit.close());

  test('une session enregistrée reconnecte le membre', () async {
    expect(cubit.state.status, AuthStatus.loading);
    service.session.add('u1');
    await pumpEventQueue();
    service.profil.add(membreTest(role: 'admin'));
    await pumpEventQueue();
    expect(cubit.state.status, AuthStatus.signedIn);
    expect(cubit.state.isAdmin, isTrue);
  });

  test('un mauvais mot de passe affiche un message clair', () async {
    service.session.add(null);
    await pumpEventQueue();
    service.error = FirebaseAuthException(code: 'invalid-credential');
    await cubit.signIn(email: 'a@b.tn', password: 'mauvais-mdp');
    expect(cubit.state.status, AuthStatus.signedOut);
    expect(cubit.state.busy, isFalse);
    expect(cubit.state.message, 'E-mail ou mot de passe incorrect.');
  });

  test('un compte sans profil peut le compléter', () async {
    service.session.add('u1');
    await pumpEventQueue();
    service.profil.add(null);
    await pumpEventQueue();
    expect(cubit.state.status, AuthStatus.profileMissing);
    await cubit.createProfile(name: 'Test', phone: '12345678');
    await pumpEventQueue();
    expect(cubit.state.status, AuthStatus.signedIn);
  });

  test('la déconnexion efface le profil', () async {
    service.session.add('u1');
    await pumpEventQueue();
    service.profil.add(membreTest());
    await pumpEventQueue();
    await cubit.signOut();
    await pumpEventQueue();
    expect(cubit.state.status, AuthStatus.signedOut);
    expect(cubit.state.membre, isNull);
  });

  test('validation des champs', () {
    expect(Validators.email('a@b.tn'), isNull);
    expect(Validators.email('a@b'), isNotNull);
    expect(Validators.telephone('1234567'), isNotNull);
    expect(Validators.motDePasse('12345678'), isNull);
  });
}
