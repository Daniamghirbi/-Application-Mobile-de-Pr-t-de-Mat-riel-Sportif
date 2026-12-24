import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/views/admin/inventory_page.dart';
import 'package:pretdematerielsportif/views/catalogue/catalogue_page.dart';

import 'helpers/fake_auth_service.dart';
import 'helpers/fake_materiel_service.dart';

const ballon = Materiel(
  id: '1',
  nom: 'Ballon',
  categorie: 'Football',
  reference: 'FB-01',
);
const raquette = Materiel(
  id: '2',
  nom: 'Raquette',
  categorie: 'Tennis',
  reference: 'TN-01',
  etat: EtatMateriel.horsService,
);

void main() {
  test('recherche et filtres du catalogue', () async {
    final cubit = MaterielCubit(FakeMaterielService([ballon, raquette]));
    addTearDown(cubit.close);
    await pumpEventQueue();
    cubit.rechercher('tn-01');
    expect(cubit.state.filtres.single.nom, 'Raquette');
    cubit.rechercher('');
    cubit.filtrerDisponibilite(FiltreDisponibilite.disponibles);
    expect(cubit.state.filtres.single.nom, 'Ballon');
    cubit.filtrerCategorie('Tennis');
    expect(cubit.state.filtres, isEmpty);
  });

  test('une fiche conserve ses valeurs dans Firestore', () {
    final copie = Materiel.fromMap('2', raquette.toMap());
    expect(copie.nom, raquette.nom);
    expect(copie.etat, EtatMateriel.horsService);
    expect(copie.empruntable, isFalse);
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = FakeAuthService();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit(auth), lazy: false),
          BlocProvider(
            create: (_) => MaterielCubit(FakeMaterielService([ballon])),
          ),
        ],
        child: MaterialApp(home: page),
      ),
    );
    auth.session.add('u1');
    await tester.pump();
    auth.profil.add(membreTest());
    await tester.pumpAndSettle();
  }

  testWidgets('le catalogue affiche l’inventaire', (tester) async {
    await open(tester, const Scaffold(body: CataloguePage()));
    await tester.scrollUntilVisible(
      find.text('Réserver'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ballon'), findsOneWidget);
  });

  testWidgets('l’admin ajoute puis supprime un matériel', (tester) async {
    await open(tester, const InventoryPage());
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Filet');
    await tester.enterText(find.byType(TextFormField).at(1), 'VB-01');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Filet'), findsOneWidget);

    await tester.tap(find.text('Supprimer').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Ballon'), findsNothing);
  });
}
