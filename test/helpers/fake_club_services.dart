import 'package:pretdematerielsportif/models/maintenance.dart';
import 'package:pretdematerielsportif/services/maintenance_service.dart';
import 'package:pretdematerielsportif/models/evenement_sportif.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/models/message.dart';
import 'package:pretdematerielsportif/services/evenement_service.dart';
import 'package:pretdematerielsportif/services/membre_service.dart';
import 'package:pretdematerielsportif/services/message_service.dart';

class FakeMessageService implements MessageService {
  final envoyes = <String>[];

  @override
  Stream<List<Message>> watch() => Stream.value([
    Message(
      id: 'm1',
      uid: 'autre',
      auteurNom: 'Autre',
      contenu: 'Salut',
      dateEnvoi: DateTime(2026, 12, 24, 10),
    ),
  ]);

  @override
  Future<void> envoyer(MembreSportif auteur, String contenu) async =>
      envoyes.add(contenu);

  @override
  Future<void> supprimer(String id) async {}
}

class FakeMembreService implements MembreService {
  @override
  Stream<List<MembreSportif>> watch() => Stream.value(const []);

  @override
  Future<void> changerStatut(String uid, StatutMembre statut) async {}
}

class FakeEvenementService implements EvenementService {
  @override
  Stream<List<EvenementSportif>> watch() => Stream.value([
    EvenementSportif(
      id: 'e1',
      titre: 'Tournoi',
      discipline: 'Tennis',
      lieu: 'Club',
      date: DateTime.now().add(const Duration(days: 5)),
    ),
  ]);

  @override
  Stream<Set<String>> watchParticipants(String id) => Stream.value({'u1'});

  @override
  Future<void> creer(EvenementSportif evenement) async {}

  @override
  Future<void> inscrire(String id, MembreSportif membre) async {}

  @override
  Future<void> desinscrire(String id, String uid) async {}
}

class FakeMaintenanceService implements MaintenanceService {
  @override
  Stream<List<Maintenance>> watch() => Stream.value([
    Maintenance(
      id: 'r1',
      materielId: '',
      materielNom: 'Filet',
      description: 'Maille cassée',
      dateDebut: DateTime(2026, 12, 20),
    ),
  ]);

  @override
  Future<void> creer({
    required String materielNom,
    required String description,
    double? cout,
  }) async {}

  @override
  Future<void> terminer(String id) async {}
}
