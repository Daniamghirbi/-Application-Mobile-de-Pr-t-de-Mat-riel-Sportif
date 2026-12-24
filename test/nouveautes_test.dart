import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pretdematerielsportif/main.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';

import 'helpers/fake_auth_service.dart';
import 'helpers/fake_club_services.dart';
import 'helpers/fake_emprunt_service.dart';
import 'helpers/fake_materiel_service.dart';

const ballon = Materiel(
  id: 'b1',
  nom: 'Ballon',
  categorie: 'Football',
  reference: 'FB-01',
  description: 'Taille 5',
  nbEmprunts: 3,
);
const cache = Materiel(
  id: 'c1',
  nom: 'Filet caché',
  categorie: 'Volleyball',
  reference: 'VB-09',
  disponible: false,
);

Emprunt pret({DateTime? prolongation}) => Emprunt(
  id: 'e1',
  membreId: 'u1',
  membreNom: 'Test Membre',
  membreTelephone: '12345678',
  materielId: 'b1',
  materielNom: 'Ballon',
  datePret: DateTime(2027, 1, 4),
  dateRetourPrevue: DateTime(2027, 1, 5),
  jours: const ['2027-01-04', '2027-01-05'],
  statut: StatutEmprunt.approuve,
  prolongationDemandee: prolongation,
);

void main() {
  late FakeAuthService auth;
  late FakeMaterielService materiels;
  late FakeEmpruntService emprunts;

  /// Lance l'app sur un petit téléphone ; [role] nul : personne n'est connecté.
  Future<void> ouvrir(
    WidgetTester tester, {
    String? role = 'membre',
    List<Emprunt> prets = const [],
  }) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    auth = FakeAuthService();
    materiels = FakeMaterielService([ballon, cache]);
    emprunts = FakeEmpruntService(prets);
    await tester.pumpWidget(
      SportAssociatifApp(
        authService: auth,
        materielService: materiels,
        empruntService: emprunts,
        messageService: FakeMessageService(),
        membreService: FakeMembreService(),
        evenementService: FakeEvenementService(),
        maintenanceService: FakeMaintenanceService(),
      ),
    );
    auth.session.add(role == null ? null : 'u1');
    await tester.pump();
    if (role != null) auth.profil.add(membreTest(role: role));
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    final cible = find.text(texte);
    await tester.ensureVisible(cible.first);
    await tester.pumpAndSettle();
    await tester.tap(cible.first);
    await tester.pumpAndSettle();
  }

  Future<void> onglet(WidgetTester tester, String nom) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(nom)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> defilerVers(WidgetTester tester, Finder cible) =>
      tester.scrollUntilVisible(
        cible,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('un visiteur consulte sans pouvoir réserver', (tester) async {
    await ouvrir(tester, role: null);
    await toucher(tester, 'Continuer en visiteur');
    await defilerVers(tester, find.text('Voir la fiche'));
    expect(find.text('Ballon'), findsOneWidget);
    expect(find.text('Filet caché'), findsNothing);
    expect(find.text('Réserver'), findsNothing);
    await toucher(tester, 'Voir la fiche');
    await defilerVers(tester, find.textContaining('Connectez-vous'));
    expect(find.text('Signaler un défaut'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await onglet(tester, 'Événements');
    await defilerVers(tester, find.text('Connectez-vous pour participer'));
    expect(find.text('Participer'), findsNothing);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Bon retour !'), findsOneWidget);
  });

  testWidgets('la fiche montre les détails et transmet un défaut', (
    tester,
  ) async {
    await ouvrir(tester);
    await onglet(tester, 'Matériel');
    await defilerVers(tester, find.text('Voir la fiche').first);
    await toucher(tester, 'Voir la fiche');
    expect(find.text('Caractéristiques'), findsOneWidget);
    expect(find.text('FB-01'), findsOneWidget);
    await defilerVers(tester, find.text('Signaler un défaut'));
    await toucher(tester, 'Signaler un défaut');
    await tester.enterText(find.byType(TextField).last, ' Crevé ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();
    expect(materiels.defauts, [('b1', 'u1', 'Crevé')]);
  });

  testWidgets('le calendrier filtre les événements par jour', (tester) async {
    await ouvrir(tester);
    await onglet(tester, 'Événements');
    final jour = DateTime.now().add(const Duration(days: 5));
    final autre = DateTime.now().add(const Duration(days: 6));
    Future<void> choisir(DateTime d) async {
      final cible = find.bySemanticsLabel(RegExp('^${formatDate(d)}'));
      if (cible.evaluate().isEmpty) {
        await tester.ensureVisible(find.byTooltip('Mois suivant'));
        await tester.tap(find.byTooltip('Mois suivant'));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(cible);
      await tester.tap(cible);
      await tester.pumpAndSettle();
    }

    await choisir(jour);
    await defilerVers(tester, find.text('Tournoi'));
    await choisir(autre);
    await defilerVers(tester, find.text('Aucun événement ce jour-là.'));
    expect(find.text('Tournoi'), findsNothing);
  });

  testWidgets('un membre demande une prolongation', (tester) async {
    await ouvrir(tester, prets: [pret()]);
    await onglet(tester, 'Emprunts');
    await toucher(tester, 'Demander une prolongation');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(emprunts.prolongations, [('e1', DateTime(2027, 1, 6))]);
  });

  testWidgets('l’administrateur accorde une prolongation', (tester) async {
    await ouvrir(
      tester,
      role: 'admin',
      prets: [pret(prolongation: DateTime(2027, 1, 7))],
    );
    await toucher(tester, 'Espace administrateur');
    await defilerVers(tester, find.text('Prolongation à traiter'));
    await defilerVers(tester, find.text('Accorder'));
    await toucher(tester, 'Accorder');
    expect(emprunts.reponses, [('e1', true)]);
  });

  testWidgets('l’app suit le mode sombre du téléphone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await ouvrir(tester);
    final contexte = tester.element(find.byType(NavigationBar));
    expect(Theme.of(contexte).brightness, Brightness.dark);
    await defilerVers(tester, find.text('Matériel populaire'));
  });

  test('populaires : triés par nombre d’emprunts, sans les indisponibles', () {
    const etat = MaterielState(
      items: [
        ballon,
        cache,
        Materiel(
          id: 'r1',
          nom: 'Raquette',
          categorie: 'Tennis',
          reference: 'TN-01',
          nbEmprunts: 8,
        ),
        Materiel(
          id: 't1',
          nom: 'Tente',
          categorie: 'Randonnée',
          reference: 'RD-01',
        ),
      ],
    );
    expect(etat.populaires.map((m) => m.id), ['r1', 'b1']);
  });
}
