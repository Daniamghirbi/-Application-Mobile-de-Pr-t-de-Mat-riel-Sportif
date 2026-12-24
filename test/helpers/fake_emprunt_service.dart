import 'dart:async';

import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/services/emprunt_service.dart';

class FakeEmpruntService implements EmpruntService {
  FakeEmpruntService([this.emprunts = const []]);

  final List<Emprunt> emprunts;
  final changements = <(String, StatutEmprunt)>[];
  String? membreDemande;
  Object? error;

  @override
  Stream<List<Emprunt>> watch({String? membreId}) {
    membreDemande = membreId;
    return Stream.value(emprunts);
  }

  @override
  Future<Set<String>> joursReserves(String materielId) async => {};

  @override
  Future<void> reserver({
    required Materiel materiel,
    required MembreSportif membre,
    required DateTime debut,
    required DateTime fin,
  }) async {}

  final prolongations = <(String, DateTime)>[];
  final reponses = <(String, bool)>[];

  @override
  Future<void> demanderProlongation(String empruntId, DateTime retour) async =>
      prolongations.add((empruntId, retour));

  @override
  Future<void> repondreProlongation(
    String empruntId, {
    required bool accepter,
  }) async => reponses.add((empruntId, accepter));

  @override
  Future<void> changerStatut(String empruntId, StatutEmprunt nouveau) async {
    if (error != null) throw error!;
    changements.add((empruntId, nouveau));
  }
}
