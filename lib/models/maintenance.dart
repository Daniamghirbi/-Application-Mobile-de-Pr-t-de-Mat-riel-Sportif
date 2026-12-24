import 'package:cloud_firestore/cloud_firestore.dart';

/// A maintenance or repair record for a piece of sports equipment.
class Maintenance {
  const Maintenance({
    required this.id,
    required this.materielId,
    required this.materielNom,
    required this.description,
    required this.dateDebut,
    this.dateFin,
    this.statut = 'en cours',
    this.cout,
    this.signalePar,
  });

  /// Défaut signalé par un membre, pas encore pris en charge.
  static const statutSignale = 'signalé';

  final String id;
  final String materielId;
  final String materielNom;
  final String description;
  final DateTime dateDebut;
  final DateTime? dateFin;
  final String statut;
  final double? cout;

  /// Uid du membre qui a signalé le défaut.
  final String? signalePar;

  bool get aTraiter => statut == statutSignale;

  Map<String, dynamic> toMap() => {
    'materielId': materielId,
    'materielNom': materielNom,
    'description': description,
    'dateDebut': Timestamp.fromDate(dateDebut),
    'dateFin': dateFin == null ? null : Timestamp.fromDate(dateFin!),
    'statut': statut,
    'cout': cout,
    if (signalePar != null) 'signalePar': signalePar,
  };

  factory Maintenance.fromMap(String id, Map<String, dynamic> data) =>
      Maintenance(
        id: id,
        materielId: data['materielId'] as String? ?? '',
        materielNom: data['materielNom'] as String? ?? 'Matériel',
        description: data['description'] as String? ?? '',
        dateDebut: _asDate(data['dateDebut']) ?? DateTime.now(),
        dateFin: _asDate(data['dateFin']),
        statut: data['statut'] as String? ?? 'en cours',
        cout: (data['cout'] as num?)?.toDouble(),
        signalePar: data['signalePar'] as String?,
      );

  static DateTime? _asDate(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
