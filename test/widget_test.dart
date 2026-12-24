import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pretdematerielsportif/main.dart';

import 'helpers/fake_auth_service.dart';
import 'helpers/fake_emprunt_service.dart';
import 'helpers/fake_materiel_service.dart';

void main() {
  late FakeAuthService service;

  Future<void> open(WidgetTester tester) async {
    // Taille d'un petit téléphone Android.
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    service = FakeAuthService();
    await tester.pumpWidget(
      SportAssociatifApp(
        authService: service,
        materielService: FakeMaterielService(),
        empruntService: FakeEmpruntService(),
      ),
    );
  }

  testWidgets('sans session, l’écran de connexion s’affiche', (tester) async {
    await open(tester);
    service.session.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Bon retour !'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('le menu admin est réservé aux administrateurs', (tester) async {
    await open(tester);
    service.session.add('u1');
    await tester.pump();
    service.profil.add(membreTest());
    await tester.pumpAndSettle();
    await tester.tap(find.text('TM'));
    await tester.pumpAndSettle();
    expect(find.text('Mon espace membre'), findsOneWidget);
    expect(find.text('Espace administrateur'), findsNothing);
  });
}
