import 'dart:async';

import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/services/materiel_service.dart';

/// Inventaire en mémoire pour les tests.
class FakeMaterielService implements MaterielService {
  FakeMaterielService([List<Materiel> items = const []]) : _items = [...items];

  final List<Materiel> _items;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Materiel>> watchAll() async* {
    yield [..._items];
    yield* _changes.stream.map((_) => [..._items]);
  }

  final defauts = <(String, String, String)>[];

  @override
  Stream<List<Materiel>> watchDisponibles() =>
      watchAll().map((items) => items.where((m) => m.disponible).toList());

  @override
  Future<void> signalerDefaut({
    required Materiel materiel,
    required String membreId,
    required String description,
  }) async => defauts.add((materiel.id, membreId, description));

  @override
  Future<void> save(Materiel materiel) async {
    _items.removeWhere((m) => m.id == materiel.id);
    _items.add(materiel);
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((m) => m.id == id);
    _changes.add(null);
  }
}
