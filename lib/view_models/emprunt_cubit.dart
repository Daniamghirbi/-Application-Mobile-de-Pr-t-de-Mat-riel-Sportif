import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/services/emprunt_service.dart';

class EmpruntState {
  const EmpruntState({
    this.loading = true,
    this.tous = const [],
    this.miens = const [],
    this.error,
  });

  final bool loading;

  /// Tous les prêts du club pour un admin, sinon ceux du membre.
  final List<Emprunt> tous;
  final List<Emprunt> miens;
  final Object? error;

  List<Emprunt> get enCours => miens
      .where((e) => !e.statut.termine && e.statut != StatutEmprunt.enAttente)
      .toList();
  List<Emprunt> get enAttente =>
      miens.where((e) => e.statut == StatutEmprunt.enAttente).toList();
  List<Emprunt> get historique => miens.where((e) => e.statut.termine).toList();
}

/// Prêts visibles par l'utilisateur et actions associées.
class EmpruntCubit extends Cubit<EmpruntState> {
  EmpruntCubit(this._service, MembreSportif membre)
    : super(const EmpruntState()) {
    _subscription = _service
        .watch(membreId: membre.estAdmin ? null : membre.uid)
        .listen(
          (liste) => emit(
            EmpruntState(
              loading: false,
              tous: liste,
              miens: liste.where((e) => e.membreId == membre.uid).toList(),
            ),
          ),
          onError: (Object error) =>
              emit(EmpruntState(loading: false, error: error)),
        );
  }

  final EmpruntService _service;
  late final StreamSubscription<List<Emprunt>> _subscription;

  Future<Set<String>> joursReserves(String materielId) =>
      _service.joursReserves(materielId);

  Future<void> reserver(
    Materiel materiel,
    MembreSportif membre,
    DateTime debut,
    DateTime fin,
  ) async => _service.reserver(
    materiel: materiel,
    membre: membre,
    debut: debut,
    fin: fin,
  );

  Future<void> changerStatut(Emprunt emprunt, StatutEmprunt statut) =>
      _service.changerStatut(emprunt.id, statut);

  Future<void> demanderProlongation(Emprunt emprunt, DateTime retour) =>
      _service.demanderProlongation(emprunt.id, retour);

  Future<void> repondreProlongation(
    Emprunt emprunt, {
    required bool accepter,
  }) => _service.repondreProlongation(emprunt.id, accepter: accepter);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
