import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pretdematerielsportif/main.dart';

import 'helpers/fake_auth_service.dart';
import 'helpers/fake_emprunt_service.dart';
import 'helpers/fake_club_services.dart';
import 'helpers/fake_materiel_service.dart';

void main() {
  late FakeAuthService service;
  late FakeMessageService messages;

  Future<void> open(WidgetTester tester) async {
    // Taille d'un petit téléphone Android.
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    service = FakeAuthService();
    messages = FakeMessageService();
    await tester.pumpWidget(
      SportAssociatifApp(
        authService: service,
        materielService: FakeMaterielService(),
        empruntService: FakeEmpruntService(),
        messageService: messages,
        membreService: FakeMembreService(),
        evenementService: FakeEvenementService(),
        maintenanceService: FakeMaintenanceService(),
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
    // Un membre arrive directement dans son espace, sans choix.
    expect(find.text('Quel espace voulez-vous ouvrir ?'), findsNothing);
    await tester.tap(find.text('TM'));
    await tester.pumpAndSettle();
    expect(find.text('Mon espace membre'), findsOneWidget);
    expect(find.text('Espace administrateur'), findsNothing);
  });

  testWidgets('chaque écran s’ouvre et un message part', (tester) async {
    await open(tester);
    service.session.add('u1');
    await tester.pump();
    service.profil.add(membreTest(role: 'admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Espace membre'));
    await tester.pumpAndSettle();
    for (final onglet in ['Matériel', 'Emprunts', 'Événements', 'Messages']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(onglet),
        ),
      );
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField), '  Bonjour  ');
    await tester.tap(find.byTooltip('Envoyer'));
    await tester.pumpAndSettle();
    expect(messages.envoyes, ['Bonjour']);

    for (final (menu, titre) in [
      ('Mon espace membre', 'Mes sports'),
      ('Espace administrateur', 'Tableau de bord admin'),
    ]) {
      await tester.tap(find.text('TM'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(menu));
      await tester.pumpAndSettle();
      expect(find.text(titre), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('Maintenance'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();
    expect(find.text('Filet'), findsOneWidget);
  });

  testWidgets('le libellé suit l’espace affiché', (tester) async {
    await open(tester);
    tester.view.physicalSize = const Size(1200, 900);
    service.session.add('u1');
    await tester.pump();
    service.profil.add(membreTest(role: 'admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Espace membre'));
    await tester.pumpAndSettle();
    expect(find.text('Membre'), findsOneWidget);
    await tester.tap(find.text('TM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Espace administrateur'));
    await tester.pumpAndSettle();
    expect(find.text('Administrateur'), findsOneWidget);
    expect(find.text('Membre'), findsNothing);
  });

  testWidgets('l’admin peut ouvrir directement son espace', (tester) async {
    await open(tester);
    service.session.add('u1');
    await tester.pump();
    service.profil.add(membreTest(role: 'admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Espace administrateur'));
    await tester.pumpAndSettle();
    expect(find.text('Tableau de bord admin'), findsOneWidget);
  });

  testWidgets('un visiteur crée un compte et devient membre', (tester) async {
    await open(tester);
    service.session.add(null);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Créer un compte membre'));
    await tester.tap(find.text('Créer un compte membre'));
    await tester.pumpAndSettle();
    final champs = find.byType(TextFormField);
    for (final (i, texte) in [
      'Visiteur Test',
      '12345678',
      'visiteur@example.com',
      'motdepasse',
      'motdepasse',
    ].indexed) {
      await tester.enterText(champs.at(i), texte);
    }
    await tester.ensureVisible(find.text('Créer mon compte'));
    await tester.tap(find.text('Créer mon compte'));
    await tester.pump();
    service.profil.add(membreTest());
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
