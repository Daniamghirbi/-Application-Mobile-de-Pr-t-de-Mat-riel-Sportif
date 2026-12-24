import 'package:cloud_firestore/cloud_firestore.dart';

enum NiveauSportif {
  debutant('Débutant'),
  intermediaire('Intermédiaire'),
  confirme('Confirmé');

  const NiveauSportif(this.libelle);
  final String libelle;
}

/// Statut d'un compte ; [valeur] est le texte enregistré dans Firestore.
enum StatutMembre {
  enAttente('en attente'),
  actif('actif'),
  suspendu('suspendu');

  const StatutMembre(this.valeur);
  final String valeur;
}

/// Profil d'un membre, stocké dans `membres/{uid}`.
class MembreSportif {
  const MembreSportif({
    required this.uid,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.dateAdhesion,
    this.role = 'membre',
    this.sportsPratiques = const [],
    this.niveauSportif = NiveauSportif.debutant,
    this.statut = StatutMembre.enAttente,
  });

  final String uid;
  final String nom;
  final String email;
  final String telephone;
  final DateTime dateAdhesion;
  final String role;
  final List<String> sportsPratiques;
  final NiveauSportif niveauSportif;
  final StatutMembre statut;

  bool get estAdmin => role == 'admin';
  bool get estActif => statut == StatutMembre.actif;

  String get initiales {
    final mots = nom.trim().split(RegExp(r'\s+')).where((m) => m.isNotEmpty);
    if (mots.isEmpty) return '?';
    return mots.take(2).map((m) => m[0].toUpperCase()).join();
  }

  factory MembreSportif.fromMap(String uid, Map<String, dynamic> data) {
    final date = data['dateAdhesion'];
    return MembreSportif(
      uid: uid,
      nom: data['nom'] as String? ?? 'Membre',
      email: data['email'] as String? ?? '',
      telephone: data['telephone'] as String? ?? '',
      // Nul tant que le serveur n'a pas confirmé l'horodatage.
      dateAdhesion: date is Timestamp ? date.toDate() : DateTime.now(),
      role: data['role'] as String? ?? 'membre',
      sportsPratiques: List<String>.from(
        data['sportsPratiques'] as List? ?? const [],
      ),
      niveauSportif: NiveauSportif.values.firstWhere(
        (n) => n.name == data['niveauSportif'],
        orElse: () => NiveauSportif.debutant,
      ),
      statut: StatutMembre.values.firstWhere(
        (s) => s.valeur == data['statut'],
        orElse: () => StatutMembre.enAttente,
      ),
    );
  }
}
