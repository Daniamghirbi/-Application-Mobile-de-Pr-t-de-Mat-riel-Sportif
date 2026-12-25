# SportAssociatif

Application Flutter et Firebase de prêt de matériel sportif pour une association : inventaire, réservations, événements et messagerie.

## Fonctionnalités

| Rôle | Accès |
|---|---|
| Visiteur | Matériel proposé au prêt et événements, sans compte |
| Membre | Catalogue avec recherche et filtres, fiche matériel, réservation par dates, prolongation, signalement de défaut, calendrier des événements, messagerie, profil |
| Administrateur | Accès membre, plus : inventaire, validation, remise, prolongation et retour des prêts, alertes, comptes membres, événements, maintenance, modération des messages |

L'interface suit le mode clair ou sombre du téléphone. Le mode d'emploi est dans le [guide utilisateur](docs/guide-utilisateur.md).

## Architecture (MVVM)

- `lib/models` : entités et conversion Firestore.
- `lib/services` : accès à Firebase Auth et Firestore.
- `lib/view_models` : Cubits, sans dépendance à l'interface.
- `lib/views` et `lib/widgets` : écrans et composants.

### Cycle d'un prêt

`en attente` → `approuvé` → `emprunté` → `retourné` (ou `refusé` / `annulé`).

Chaque jour réservé est un document `materiel/{id}/creneaux/{AAAA-MM-JJ}`, créé dans la même transaction que la demande. Deux réservations du même objet le même jour sont donc impossibles. Un objet ne peut pas être remis à un membre tant que le précédent ne l'a pas rendu. Une réservation dure 14 jours au maximum ; chaque prolongation accordée ajoute jusqu'à 7 jours, verrouillés de la même façon.

## Installation

Prérequis : Flutter 3.50, Android Studio avec le SDK Android 36, JDK 17 ou plus récent. Sous Windows, placer le projet dans un chemin sans accent.

Le projet est déjà relié à sa base Firebase : lancer `flutter pub get`, puis `flutter run`.

Pour utiliser un autre projet Firebase :

1. Activer la connexion E-mail/Mot de passe et créer une base Firestore.
2. Ajouter une application Android `com.example.pretdematerielsportif`, remplacer `android/app/google-services.json` et adapter `lib/utils/firebase_config.dart`.
3. Publier le contenu de `firestore.rules` dans la console Firebase.

Pour créer le premier administrateur, s'inscrire dans l'application, puis mettre `role` à `admin` dans son document `membres/{uid}`.

APK : `flutter build apk --release`, généré dans `build/app/outputs/flutter-apk/`.

## Maquettes

Fichier Figma interactif : [ouvrir les maquettes](https://www.figma.com/design/frVdzr7mmMehUgVcD5DMqt/SportAssociatif). Pour naviguer entre les écrans : [lancer le prototype](https://www.figma.com/proto/frVdzr7mmMehUgVcD5DMqt/SportAssociatif).

Les 14 écrans sont dans [`docs/maquettes`](docs/maquettes) : `maquettes-figma.svg` s'importe dans Figma, `maquettes.pdf` se lit partout.

![Aperçu des maquettes](docs/maquettes/apercu.png)

## Tests

- Application : `flutter test`
- Règles Firestore (Node 22+ et Java 21+) : `cd firestore_tests`, `npm install`, puis `npm test`

## Limites

Firebase Storage n'est pas activé, pour rester sur le forfait gratuit Spark : le matériel est illustré par des icônes. Ne sont pas inclus : scan QR, notifications push, avis et notes, liste de souhaits, forum par discipline, import/export et rapports.
