import 'package:cloud_firestore/cloud_firestore.dart';

class EvenementSportif {
  const EvenementSportif({
    required this.id,
    required this.titre,
    required this.discipline,
    required this.lieu,
    required this.date,
    this.participants = const [],
  });

  final String id;
  final String titre;
  final String discipline;
  final String lieu;
  final DateTime date;
  final List<String> participants;

  Map<String, dynamic> toMap() => {
    'titre': titre,
    'discipline': discipline,
    'lieu': lieu,
    'date': Timestamp.fromDate(date),
    'participants': participants,
  };

  factory EvenementSportif.fromMap(String id, Map<String, dynamic> data) {
    final rawDate = data['date'];
    return EvenementSportif(
      id: id,
      titre: data['titre'] as String? ?? 'Événement sportif',
      discipline: data['discipline'] as String? ?? '',
      lieu: data['lieu'] as String? ?? '',
      date: rawDate is Timestamp
          ? rawDate.toDate()
          : rawDate is DateTime
          ? rawDate
          : DateTime.now(),
      participants: List<String>.from(
        data['participants'] as List? ?? const [],
      ),
    );
  }
}
