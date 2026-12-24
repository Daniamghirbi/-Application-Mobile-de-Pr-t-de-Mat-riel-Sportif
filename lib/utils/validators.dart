/// Règles de saisie des formulaires. Chaque méthode renvoie `null` si la
/// valeur est correcte, sinon le message à afficher.
class Validators {
  Validators._();

  static String? obligatoire(String? value) =>
      (value?.trim().isEmpty ?? true) ? 'Champ obligatoire' : null;

  static String? email(String? value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Entrez une adresse e-mail valide';

  static String? telephone(String? value) =>
      RegExp(r'^\d{8}$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Entrez exactement 8 chiffres';

  static String? motDePasse(String? value) =>
      (value?.length ?? 0) < 8 ? '8 caractères minimum' : null;
}
