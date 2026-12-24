import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/widgets/emprunt_item.dart';

import 'helpers/fake_auth_service.dart';
import 'helpers/fake_emprunt_service.dart';

Emprunt pret(String id, StatutEmprunt statut, {String membre = 'u1'}) =>
    Emprunt(
      id: id,
      membreId: membre,
      membreNom: 'Test',
      membreTelephone: '12345678',
      materielId: 'm1',
      materielNom: 'Ballon',
      datePret: DateTime(2027, 1, 1),
      dateRetourPrevue: DateTime(2027, 1, 3),
      jours: joursEntre(DateTime(2027, 1, 1), DateTime(2027, 1, 3)),
      statut: statut,
    );

void main() {
  test('les jours réservés incluent le début, la fin et les fins de mois', () {
    expect(joursEntre(DateTime(2027, 1, 30), DateTime(2027, 2, 1)), [
      '2027-01-30',
      '2027-01-31',
      '2027-02-01',
    ]);
  });

  test('un prêt est en retard le lendemain de la date prévue', () {
    final emprunt = pret('e', StatutEmprunt.emprunte);
    expect(emprunt.enRetard(DateTime(2027, 1, 3, 23)), isFalse);
    expect(emprunt.enRetard(DateTime(2027, 1, 4)), isTrue);
  });

  test('un prêt suit l’ordre demande, validation, remise, retour', () {
    expect(
      StatutEmprunt.enAttente.suivants,
      isNot(contains(StatutEmprunt.retourne)),
    );
    expect(StatutEmprunt.emprunte.suivants, [StatutEmprunt.retourne]);
    expect(StatutEmprunt.retourne.suivants, isEmpty);
  });

  test('Firestore restitue le prêt à l’identique', () {
    final copie = Emprunt.fromMap(
      'e',
      pret('e', StatutEmprunt.approuve).toMap(),
    );
    expect(copie.statut, StatutEmprunt.approuve);
    expect(copie.jours, hasLength(3));
  });

  test('un membre ne demande que ses prêts, l’admin demande tout', () async {
    final service = FakeEmpruntService([
      pret('a', StatutEmprunt.enAttente),
      pret('b', StatutEmprunt.emprunte, membre: 'autre'),
    ]);
    final membre = EmpruntCubit(service, membreTest());
    expect(service.membreDemande, 'u1');
    final admin = EmpruntCubit(service, membreTest(role: 'admin'));
    expect(service.membreDemande, isNull);
    await pumpEventQueue();
    expect(admin.state.tous, hasLength(2));
    expect(admin.state.miens, hasLength(1));
    await membre.close();
    await admin.close();
  });

  testWidgets('l’admin confirme un retour et voit les erreurs', (tester) async {
    final service = FakeEmpruntService();
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => EmpruntCubit(service, membreTest(role: 'admin')),
        child: MaterialApp(
          home: Scaffold(
            body: EmpruntItem(
              emprunt: pret('e', StatutEmprunt.emprunte),
              admin: true,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Confirmer le retour'));
    await tester.pumpAndSettle();
    expect(service.changements, [('e', StatutEmprunt.retourne)]);

    service.error = const MetierException('Déjà rendu.');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer le retour'));
    await tester.pumpAndSettle();
    expect(find.text('Déjà rendu.'), findsOneWidget);
  });
}
