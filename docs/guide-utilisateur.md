# Guide utilisateur de SportAssociatif

SportAssociatif permet d'emprunter le matériel de votre club, de suivre ses événements et d'échanger avec les autres membres.

## Installer l'application

1. Sur un téléphone Android 7 ou plus récent, téléchargez `SportAssociatif.apk` depuis la page **Releases** du projet GitHub.
2. Ouvrez le fichier et autorisez l'installation si Android le demande : l'application ne vient pas du Play Store.
3. Gardez une connexion Internet pendant l'utilisation.

L'application passe en mode sombre quand le téléphone est en mode sombre.

## Visiteur : regarder sans compte

Sur l'écran de connexion, touchez **Continuer en visiteur**. Vous voyez le matériel proposé au prêt et les événements. Pour réserver ou participer, il faut un compte.

## Membre

### Créer un compte

Touchez **Créer un compte membre**, remplissez le formulaire, puis validez. Le mot de passe contient au moins 8 caractères. En cas d'oubli, touchez **Mot de passe oublié ?** : un e-mail vous permet d'en choisir un autre.

### Emprunter du matériel

1. Ouvrez **Matériel** et cherchez par nom, référence, sport ou état.
2. Touchez **Voir la fiche** pour lire les caractéristiques et voir les 14 prochains jours.
3. Touchez **Réserver**, choisissez les dates (14 jours au maximum), puis **Enregistrer**. Les jours déjà réservés ne peuvent pas être choisis.
4. Suivez votre demande dans **Emprunts**.

| Statut | Signification |
|---|---|
| en attente | Le responsable n'a pas encore répondu. Vous pouvez annuler. |
| approuvé | Vous pouvez aller chercher le matériel. |
| emprunté | Le matériel est chez vous. |
| en retard | La date de retour est dépassée. |
| retourné | Le prêt est terminé. |
| refusé, annulé | Le prêt n'a pas lieu. |

### Garder le matériel plus longtemps

Dans **Emprunts**, touchez **Demander une prolongation** et choisissez une date, 7 jours au plus après le retour prévu. La nouvelle date compte seulement quand le responsable l'accorde.

### Signaler un défaut

Sur la fiche du matériel, touchez **Signaler un défaut** et décrivez le problème.

### Événements, messages et profil

- **Événements** : un point marque les jours avec un événement. Touchez un jour pour filtrer, puis **Participer**.
- **Messages** : écrivez à tout le club. Un appui long sur votre message permet de le supprimer.
- **Profil** : touchez vos initiales en haut à droite, puis **Mon espace membre**, pour modifier vos informations et vos sports.

## Administrateur

Après la connexion, choisissez **Espace administrateur**. Vos initiales, en haut à droite, permettent de changer d'espace.

| Tâche | Où |
|---|---|
| Ajouter, modifier ou supprimer du matériel | **Inventaire** |
| Valider ou refuser une demande | **Fiches des prêts** |
| Remettre le matériel, puis confirmer son retour | **Fiches des prêts** |
| Accorder ou refuser une prolongation | **Fiches des prêts** |
| Suspendre ou réactiver un compte | **Membres** |
| Suivre les réparations et les défauts signalés | **Maintenance** |
| Créer un événement | Onglet **Événements** |
| Supprimer un message | Onglet **Messages**, appui long |

**Alertes à traiter** regroupe les demandes, les prolongations, les défauts et les retards. Un matériel avec un prêt ou une demande en cours ne peut pas être supprimé.

## En cas de problème

| Message | Que faire |
|---|---|
| Connexion Internet indisponible | Vérifiez le Wi-Fi ou les données mobiles. |
| E-mail ou mot de passe incorrect | Vérifiez la saisie ou utilisez **Mot de passe oublié ?**. |
| Ces dates viennent d'être réservées | Un autre membre a été plus rapide : choisissez d'autres dates. |
| Accès refusé par les règles Firestore | Votre compte est peut-être suspendu : contactez le responsable. |
