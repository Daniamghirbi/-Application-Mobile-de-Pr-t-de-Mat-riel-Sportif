import 'package:cloud_firestore/cloud_firestore.dart';

enum EtatMateriel {
  neuf('Neuf'),
  bon('Bon état'),
  use('Usé'),
  horsService('Hors service');

  const EtatMateriel(this.libelle);
  final String libelle;
}

const categoriesMateriel = [
  'Football',
  'Tennis',
  'Basketball',
  'Volleyball',
  'Fitness',
  'Randonnée',
  'Autre',
];

/// Un objet physique du club, stocké dans `materiel/{id}`.
class Materiel {
  const Materiel({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.reference,
    this.description = '',
    this.etat = EtatMateriel.bon,
    this.disponible = true,
    this.dateAjout,
    this.nbEmprunts = 0,
  });

  final String id;
  final String nom;
  final String categorie;
  final String reference;
  final String description;
  final EtatMateriel etat;

  /// L'administrateur autorise le prêt de cet objet.
  final bool disponible;
  final DateTime? dateAjout;

  /// Nombre de remises à un membre, tenu à jour par les prêts.
  final int nbEmprunts;

  bool get empruntable => disponible && etat != EtatMateriel.horsService;

  Map<String, dynamic> toMap() => {
    'nom': nom,
    'categorie': categorie,
    'reference': reference,
    'description': description,
    'etat': etat.name,
    'disponible': disponible,
  };

  factory Materiel.fromMap(String id, Map<String, dynamic> data) {
    final date = data['dateAjout'];
    return Materiel(
      id: id,
      nom: data['nom'] as String? ?? 'Matériel',
      categorie: data['categorie'] as String? ?? 'Autre',
      reference: data['reference'] as String? ?? '',
      description: data['description'] as String? ?? '',
      etat: EtatMateriel.values.firstWhere(
        (e) => e.name == data['etat'],
        orElse: () => EtatMateriel.bon,
      ),
      disponible: data['disponible'] as bool? ?? true,
      dateAjout: date is Timestamp ? date.toDate() : null,
      nbEmprunts: (data['nbEmprunts'] as num?)?.toInt() ?? 0,
    );
  }
}
