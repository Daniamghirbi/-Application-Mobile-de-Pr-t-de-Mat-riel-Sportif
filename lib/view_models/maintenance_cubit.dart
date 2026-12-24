import 'package:pretdematerielsportif/models/maintenance.dart';
import 'package:pretdematerielsportif/services/maintenance_service.dart';
import 'package:pretdematerielsportif/view_models/liste_cubit.dart';

class MaintenanceCubit extends ListeCubit<Maintenance> {
  MaintenanceCubit(this._service) : super(_service.watch());
  final MaintenanceService _service;

  Future<void> creer({
    required String materielNom,
    required String description,
    double? cout,
  }) => _service.creer(
    materielNom: materielNom,
    description: description,
    cout: cout,
  );

  Future<void> terminer(String id) => _service.terminer(id);
}
