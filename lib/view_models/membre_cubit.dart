import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/services/membre_service.dart';
import 'package:pretdematerielsportif/view_models/liste_cubit.dart';

/// Liste des membres ; réservé à l'administrateur par les règles Firestore.
class MembreCubit extends ListeCubit<MembreSportif> {
  MembreCubit(this._service) : super(_service.watch());
  final MembreService _service;

  Future<void> changerStatut(MembreSportif membre, StatutMembre statut) =>
      _service.changerStatut(membre.uid, statut);
}
