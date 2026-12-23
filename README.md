# SportAssociatif

Application Flutter de gestion du matériel sportif, des prêts, des événements et des échanges du club.

## Firebase

- Firebase Authentication gère les comptes membres.
- Cloud Firestore stocke les profils, les prêts, les événements et les messages.
- Firebase Storage n'est pas activé afin de garder le projet sur le forfait Spark, sans compte de facturation Cloud.
- Le catalogue utilise les icônes intégrées à Flutter pour illustrer le matériel. L'application ne téléverse pas de photos.

Les photos téléversées pourront être ajoutées si le projet passe ultérieurement au forfait Blaze et qu'un bucket Cloud Storage est créé.
