enum NiveauSportif { debutant, intermediaire, confirme }

enum StatutMembre { enAttente, actif, suspendu }

class MembreSportif {
  const MembreSportif({
    required this.uid,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.dateAdhesion,
    this.sportsPratiques = const [],
    this.nbEmpruntsEnCours = 0,
    this.niveauSportif = NiveauSportif.debutant,
    this.statut = StatutMembre.enAttente,
  });

  final String uid;
  final String nom;
  final String email;
  final String telephone;
  final DateTime dateAdhesion;
  final List<String> sportsPratiques;
  final int nbEmpruntsEnCours;
  final NiveauSportif niveauSportif;
  final StatutMembre statut;
}
