# SportAssociatif

Application Flutter et Firebase de prêt de matériel sportif pour une association : inventaire, réservations, événements et messagerie.

## Fonctionnalités

| Rôle | Accès |
|---|---|
| Membre | Catalogue avec recherche et filtres, réservation par dates, suivi et annulation de ses demandes, événements, messagerie, profil |
| Administrateur | Accès membre, plus : inventaire, validation, remise et retour des prêts, comptes membres, événements, maintenance, modération des messages |

## Architecture (MVVM)

- `lib/models` : entités et conversion Firestore.
- `lib/services` : accès à Firebase Auth et Firestore.
- `lib/view_models` : Cubits, sans dépendance à l'interface.
- `lib/views` et `lib/widgets` : écrans et composants.

### Cycle d'un prêt

`en attente` → `approuvé` → `emprunté` → `retourné` (ou `refusé` / `annulé`).

Chaque jour réservé est un document `materiel/{id}/creneaux/{AAAA-MM-JJ}`, créé dans la même transaction que la demande. Deux réservations du même objet le même jour sont donc impossibles. Un objet ne peut pas être remis à un membre tant que le précédent ne l'a pas rendu. Un prêt dure 14 jours au maximum.

## Installation

Prérequis : Flutter 3.50, Android Studio avec le SDK Android 36, JDK 17 ou plus récent. Sous Windows, placer le projet dans un chemin sans accent.

1. Dans Firebase, activer la connexion E-mail/Mot de passe et créer une base Firestore.
2. Ajouter une application Android `com.example.pretdematerielsportif` et placer `google-services.json` dans `android/app/`.
3. Publier le contenu de `firestore.rules` dans la console Firebase.
4. Lancer `flutter pub get`, puis `flutter run`.

Pour créer le premier administrateur, s'inscrire dans l'application, puis mettre `role` à `admin` dans son document `membres/{uid}`.

APK : `flutter build apk --release`, généré dans `build/app/outputs/flutter-apk/`.

## Maquettes

Les 12 écrans sont dans [`docs/maquettes`](docs/maquettes) : `maquettes-figma.svg` s'importe dans Figma, `maquettes.pdf` se lit partout.

![Aperçu des maquettes](docs/maquettes/apercu.png)

## Tests

- Application : `flutter test`
- Règles Firestore (Node 22+ et Java 21+) : `cd firestore_tests`, `npm install`, puis `npm test`

## Limites

Firebase Storage n'est pas activé, pour rester sur le forfait gratuit Spark : le matériel est illustré par des icônes. Le scan QR et les notifications push ne sont pas inclus.
