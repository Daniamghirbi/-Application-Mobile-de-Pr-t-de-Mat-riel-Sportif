import 'package:cloud_firestore/cloud_firestore.dart';

class Emprunt {
  const Emprunt({
    required this.id,
    required this.membreId,
    required this.membreNom,
    required this.membreTelephone,
    required this.materielNom,
    required this.datePret,
    required this.dateRetourPrevue,
    this.dateRetourEffective,
    this.statut = 'en attente',
  });

  final String id;
  final String membreId;
  final String membreNom;
  final String membreTelephone;
  final String materielNom;
  final DateTime datePret;
  final DateTime dateRetourPrevue;
  final DateTime? dateRetourEffective;
  final String statut;

  Map<String, dynamic> toMap() => {
    'membreId': membreId,
    'membreNom': membreNom,
    'membreTelephone': membreTelephone,
    'materielNom': materielNom,
    'datePret': datePret,
    'dateRetourPrevue': dateRetourPrevue,
    'dateRetourEffective': dateRetourEffective,
    'statut': statut,
  };

  factory Emprunt.fromMap(String id, Map<String, dynamic> data) => Emprunt(
    id: id,
    membreId: data['membreId'] as String? ?? '',
    membreNom: data['membreNom'] as String? ?? 'Membre',
    membreTelephone: data['membreTelephone'] as String? ?? '',
    materielNom: data['materielNom'] as String? ?? 'Matériel',
    datePret: _asDate(data['datePret']) ?? DateTime.now(),
    dateRetourPrevue: _asDate(data['dateRetourPrevue']) ?? DateTime.now(),
    dateRetourEffective: _asDate(data['dateRetourEffective']),
    statut: data['statut'] as String? ?? 'en attente',
  );

  static DateTime? _asDate(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
