import 'package:cloud_firestore/cloud_firestore.dart';

/// Étapes d'un prêt ; [libelle] est aussi la valeur stockée dans Firestore.
enum StatutEmprunt {
  enAttente('en attente'),
  approuve('approuvé'),
  emprunte('emprunté'),
  retourne('retourné'),
  refuse('refusé'),
  annule('annulé');

  const StatutEmprunt(this.libelle);
  final String libelle;

  /// Le prêt est clos : ses jours sont libérés.
  bool get termine => index >= retourne.index;

  List<StatutEmprunt> get suivants => switch (this) {
    enAttente => const [approuve, refuse, annule],
    approuve => const [emprunte, refuse],
    emprunte => const [retourne],
    _ => const [],
  };
}

/// Demande de prêt d'un membre, stockée dans `emprunts/{id}`.
class Emprunt {
  const Emprunt({
    required this.id,
    required this.membreId,
    required this.membreNom,
    required this.membreTelephone,
    required this.materielId,
    required this.materielNom,
    required this.datePret,
    required this.dateRetourPrevue,
    this.jours = const [],
    this.dateRetourEffective,
    this.statut = StatutEmprunt.enAttente,
    this.prolongationDemandee,
  });

  static const dureeMaxJours = 14;
  static const prolongationMaxJours = 7;

  final String id;
  final String membreId;
  final String membreNom;
  final String membreTelephone;
  final String materielId;
  final String materielNom;
  final DateTime datePret;
  final DateTime dateRetourPrevue;

  /// Jours verrouillés dans `materiel/{materielId}/creneaux`.
  final List<String> jours;
  final DateTime? dateRetourEffective;
  final StatutEmprunt statut;

  /// Nouvelle date de retour souhaitée, en attente de l'administrateur.
  final DateTime? prolongationDemandee;

  bool get _actif =>
      statut == StatutEmprunt.approuve || statut == StatutEmprunt.emprunte;

  /// Les anciens prêts n'ont pas de jours verrouillés : rien à prolonger.
  bool get prolongeable =>
      _actif && jours.isNotEmpty && prolongationDemandee == null;

  bool get prolongationATraiter => _actif && prolongationDemandee != null;

  /// En retard à partir du lendemain de la date de retour prévue.
  bool enRetard(DateTime maintenant) =>
      statut == StatutEmprunt.emprunte &&
      !maintenant.isBefore(
        DateTime(
          dateRetourPrevue.year,
          dateRetourPrevue.month,
          dateRetourPrevue.day + 1,
        ),
      );

  Map<String, dynamic> toMap() => {
    'membreId': membreId,
    'membreNom': membreNom,
    'membreTelephone': membreTelephone,
    'materielId': materielId,
    'materielNom': materielNom,
    'datePret': Timestamp.fromDate(datePret),
    'dateRetourPrevue': Timestamp.fromDate(dateRetourPrevue),
    'jours': jours,
    'dateRetourEffective': dateRetourEffective == null
        ? null
        : Timestamp.fromDate(dateRetourEffective!),
    'statut': statut.libelle,
  };

  factory Emprunt.fromMap(String id, Map<String, dynamic> data) => Emprunt(
    id: id,
    membreId: data['membreId'] as String? ?? '',
    membreNom: data['membreNom'] as String? ?? 'Membre',
    membreTelephone: data['membreTelephone'] as String? ?? '',
    materielId: data['materielId'] as String? ?? '',
    materielNom: data['materielNom'] as String? ?? 'Matériel',
    datePret: _asDate(data['datePret']) ?? DateTime.now(),
    dateRetourPrevue: _asDate(data['dateRetourPrevue']) ?? DateTime.now(),
    jours: List<String>.from(data['jours'] as List? ?? const []),
    dateRetourEffective: _asDate(data['dateRetourEffective']),
    prolongationDemandee: _asDate(data['prolongationDemandee']),
    statut: StatutEmprunt.values.firstWhere(
      (s) => s.libelle == data['statut'],
      orElse: () => StatutEmprunt.enAttente,
    ),
  );

  static DateTime? _asDate(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
