import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/services/materiel_service.dart';

enum FiltreDisponibilite {
  tous('Tous'),
  disponibles('Disponibles'),
  indisponibles('Indisponibles');

  const FiltreDisponibilite(this.libelle);
  final String libelle;
}

class MaterielState {
  const MaterielState({
    this.loading = true,
    this.items = const [],
    this.error,
    this.recherche = '',
    this.categorie,
    this.disponibilite = FiltreDisponibilite.tous,
  });

  final bool loading;
  final List<Materiel> items;
  final Object? error;
  final String recherche;

  /// `null` : toutes les catégories.
  final String? categorie;
  final FiltreDisponibilite disponibilite;

  /// Inventaire après recherche (nom, catégorie, référence, état) et filtres.
  List<Materiel> get filtres {
    final texte = recherche.trim().toLowerCase();
    return items.where((m) {
      final trouve = [
        m.nom,
        m.categorie,
        m.reference,
        m.etat.libelle,
      ].any((champ) => champ.toLowerCase().contains(texte));
      return trouve &&
          (categorie == null || m.categorie == categorie) &&
          switch (disponibilite) {
            FiltreDisponibilite.tous => true,
            FiltreDisponibilite.disponibles => m.empruntable,
            FiltreDisponibilite.indisponibles => !m.empruntable,
          };
    }).toList();
  }

  /// Les plus empruntés du club.
  List<Materiel> get populaires {
    final liste = items
        .where((m) => m.empruntable && m.nbEmprunts > 0)
        .toList();
    liste.sort((a, b) => b.nbEmprunts.compareTo(a.nbEmprunts));
    return liste.take(3).toList();
  }

  List<Materiel> get nouveautes {
    final liste = items.where((m) => m.empruntable).toList();
    final ancien = DateTime(2000);
    liste.sort(
      (a, b) => (b.dateAjout ?? ancien).compareTo(a.dateAjout ?? ancien),
    );
    return liste.take(3).toList();
  }
}

/// Inventaire du club et critères de recherche du catalogue.
class MaterielCubit extends Cubit<MaterielState> {
  /// Un [visiteur] ne voit que le matériel proposé au prêt.
  MaterielCubit(this._service, {bool visiteur = false})
    : super(const MaterielState()) {
    _subscription =
        (visiteur ? _service.watchDisponibles() : _service.watchAll()).listen(
          (items) => _update(items: items),
          onError: (Object error) => _update(error: error),
        );
  }

  final MaterielService _service;
  late final StreamSubscription<List<Materiel>> _subscription;

  void rechercher(String texte) => _update(recherche: texte);

  void filtrerDisponibilite(FiltreDisponibilite filtre) =>
      _update(disponibilite: filtre);

  void filtrerCategorie(String? categorie) => emit(
    MaterielState(
      loading: state.loading,
      items: state.items,
      error: state.error,
      recherche: state.recherche,
      categorie: categorie,
      disponibilite: state.disponibilite,
    ),
  );

  /// Les erreurs sont transmises à la vue, qui affiche le message.
  Future<void> enregistrer(Materiel materiel) => _service.save(materiel);

  Future<void> signalerDefaut(
    Materiel materiel, {
    required String membreId,
    required String description,
  }) => _service.signalerDefaut(
    materiel: materiel,
    membreId: membreId,
    description: description,
  );

  Future<void> supprimer(String id) => _service.delete(id);

  void _update({
    List<Materiel>? items,
    Object? error,
    String? recherche,
    FiltreDisponibilite? disponibilite,
  }) => emit(
    MaterielState(
      loading: state.loading && items == null && error == null,
      items: items ?? state.items,
      error: items != null ? null : error ?? state.error,
      recherche: recherche ?? state.recherche,
      categorie: state.categorie,
      disponibilite: disponibilite ?? state.disponibilite,
    ),
  );

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
