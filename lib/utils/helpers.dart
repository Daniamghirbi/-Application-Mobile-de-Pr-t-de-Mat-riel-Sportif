/// Erreur métier dont le message peut être montré tel quel à l'utilisateur.
class MetierException implements Exception {
  const MetierException(this.message);
  final String message;

  @override
  String toString() => message;
}

String _deux(int n) => n.toString().padLeft(2, '0');

String formatDate(DateTime d) => '${_deux(d.day)}/${_deux(d.month)}/${d.year}';

/// Identifiant d'un jour réservé, par exemple `2027-01-05`.
String jourId(DateTime d) => '${d.year}-${_deux(d.month)}-${_deux(d.day)}';

/// Tous les jours de [debut] à [fin] inclus.
List<String> joursEntre(DateTime debut, DateTime fin) => [
  for (
    var d = DateTime(debut.year, debut.month, debut.day);
    !d.isAfter(fin);
    d = DateTime(d.year, d.month, d.day + 1)
  )
    jourId(d),
];
