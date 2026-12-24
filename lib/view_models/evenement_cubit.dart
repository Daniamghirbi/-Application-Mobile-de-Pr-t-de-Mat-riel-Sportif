import 'package:pretdematerielsportif/models/evenement_sportif.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/services/evenement_service.dart';
import 'package:pretdematerielsportif/view_models/liste_cubit.dart';

class EvenementCubit extends ListeCubit<EvenementSportif> {
  EvenementCubit(this._service) : super(_service.watch());
  final EvenementService _service;

  List<EvenementSportif> aVenir(DateTime maintenant) =>
      state.items.where((e) => e.date.isAfter(maintenant)).toList();

  Stream<Set<String>> participants(String id) => _service.watchParticipants(id);

  Future<void> creer(EvenementSportif evenement) => _service.creer(evenement);

  Future<void> basculerInscription(
    String id,
    MembreSportif membre, {
    required bool inscrit,
  }) => inscrit
      ? _service.desinscrire(id, membre.uid)
      : _service.inscrire(id, membre);
}
