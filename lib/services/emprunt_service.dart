import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';

/// Réservations et prêts. Chaque jour réservé est un document de
/// `materiel/{id}/creneaux`, créé dans la même transaction que la demande.
class EmpruntService {
  EmpruntService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _emprunts =>
      _db.collection('emprunts');

  DocumentReference<Map<String, dynamic>> _materiel(String id) =>
      _db.collection('materiel').doc(id);

  /// Prêts d'un membre, ou de tout le club si [membreId] est nul (admin).
  Stream<List<Emprunt>> watch({String? membreId}) {
    final requete = membreId == null
        ? _emprunts
        : _emprunts.where('membreId', isEqualTo: membreId);
    return requete.snapshots().map(
      (snapshot) =>
          [for (final doc in snapshot.docs) Emprunt.fromMap(doc.id, doc.data())]
            ..sort((a, b) => b.datePret.compareTo(a.datePret)),
    );
  }

  Future<Set<String>> joursReserves(String materielId) async {
    final creneaux = await _materiel(materielId).collection('creneaux').get();
    return creneaux.docs.map((doc) => doc.id).toSet();
  }

  /// Lance une transaction en gardant intacts nos messages d'erreur : sur le
  /// Web, le SDK Firebase les remplace par une erreur JavaScript.
  Future<void> _executer(
    Future<void> Function(Transaction transaction) action,
  ) async {
    MetierException? refus;
    try {
      await _db.runTransaction((transaction) async {
        refus = null;
        try {
          await action(transaction);
        } on MetierException catch (error) {
          refus = error;
          rethrow;
        }
      });
    } catch (_) {
      if (refus != null) throw refus!;
      rethrow;
    }
  }

  Future<void> reserver({
    required Materiel materiel,
    required MembreSportif membre,
    required DateTime debut,
    required DateTime fin,
  }) {
    final jours = joursEntre(debut, fin);
    if (jours.isEmpty || jours.length > Emprunt.dureeMaxJours) {
      throw const MetierException(
        'La durée doit être de 1 à ${Emprunt.dureeMaxJours} jours.',
      );
    }
    final demande = _emprunts.doc();
    final fiche = _materiel(materiel.id);
    final creneaux = [
      for (final jour in jours) fiche.collection('creneaux').doc(jour),
    ];
    return _executer((transaction) async {
      final data = (await transaction.get(fiche)).data();
      if (data == null || !Materiel.fromMap(fiche.id, data).empruntable) {
        throw const MetierException('Ce matériel n’est plus disponible.');
      }
      for (final creneau in creneaux) {
        if ((await transaction.get(creneau)).exists) {
          throw const MetierException('Ces dates viennent d’être réservées.');
        }
      }
      transaction.set(
        demande,
        Emprunt(
          id: demande.id,
          membreId: membre.uid,
          membreNom: membre.nom,
          membreTelephone: membre.telephone,
          materielId: materiel.id,
          materielNom: materiel.nom,
          datePret: debut,
          dateRetourPrevue: fin,
          jours: jours,
        ).toMap(),
      );
      for (final creneau in creneaux) {
        transaction.set(creneau, {'empruntId': demande.id});
      }
    });
  }

  /// Fait avancer un prêt en vérifiant l'étape actuelle côté serveur.
  Future<void> changerStatut(String empruntId, StatutEmprunt nouveau) {
    final reference = _emprunts.doc(empruntId);
    return _executer((transaction) async {
      final data = (await transaction.get(reference)).data();
      if (data == null) throw const MetierException('Prêt introuvable.');
      final emprunt = Emprunt.fromMap(empruntId, data);
      if (!emprunt.statut.suivants.contains(nouveau)) {
        throw MetierException('Ce prêt est déjà ${emprunt.statut.libelle}.');
      }

      // Les anciennes demandes n'avaient pas de materielId.
      final fiche = emprunt.materielId.isEmpty
          ? null
          : _materiel(emprunt.materielId);
      final remise =
          nouveau == StatutEmprunt.emprunte ||
          nouveau == StatutEmprunt.retourne;
      if (fiche != null && remise) {
        final materiel = (await transaction.get(fiche)).data();
        final detenteur = materiel?['empruntActifId'];
        if (nouveau == StatutEmprunt.emprunte &&
            detenteur != null &&
            detenteur != empruntId) {
          throw const MetierException(
            'Ce matériel n’a pas encore été rendu par le membre précédent.',
          );
        }
        if (materiel != null) {
          transaction.update(fiche, {
            'empruntActifId': nouveau == StatutEmprunt.emprunte
                ? empruntId
                : FieldValue.delete(),
            if (nouveau == StatutEmprunt.emprunte)
              'nbEmprunts': FieldValue.increment(1),
          });
        }
      }

      transaction.update(reference, {
        'statut': nouveau.libelle,
        if (nouveau == StatutEmprunt.retourne)
          'dateRetourEffective': FieldValue.serverTimestamp(),
      });
      if (fiche != null && nouveau.termine) {
        for (final jour in emprunt.jours) {
          transaction.delete(fiche.collection('creneaux').doc(jour));
        }
      }
    });
  }

  Future<void> demanderProlongation(String empruntId, DateTime retour) =>
      _emprunts.doc(empruntId).update({
        'prolongationDemandee': Timestamp.fromDate(retour),
      });

  /// Accepte (en verrouillant les jours ajoutés) ou refuse une prolongation.
  Future<void> repondreProlongation(
    String empruntId, {
    required bool accepter,
  }) {
    final reference = _emprunts.doc(empruntId);
    return _executer((transaction) async {
      final data = (await transaction.get(reference)).data();
      if (data == null) throw const MetierException('Prêt introuvable.');
      final emprunt = Emprunt.fromMap(empruntId, data);
      if (!emprunt.prolongationATraiter) {
        throw const MetierException('Cette demande a déjà été traitée.');
      }
      if (!accepter) {
        transaction.update(reference, {
          'prolongationDemandee': FieldValue.delete(),
        });
        return;
      }
      final ancien = emprunt.dateRetourPrevue;
      final ajoutes = joursEntre(
        DateTime(ancien.year, ancien.month, ancien.day + 1),
        emprunt.prolongationDemandee!,
      );
      final creneaux = [
        for (final jour in ajoutes)
          _materiel(emprunt.materielId).collection('creneaux').doc(jour),
      ];
      for (final creneau in creneaux) {
        if ((await transaction.get(creneau)).exists) {
          throw const MetierException(
            'Ce matériel est déjà réservé pendant la prolongation.',
          );
        }
      }
      transaction.update(reference, {
        'dateRetourPrevue': Timestamp.fromDate(emprunt.prolongationDemandee!),
        'jours': [...emprunt.jours, ...ajoutes],
        'prolongationDemandee': FieldValue.delete(),
      });
      for (final creneau in creneaux) {
        transaction.set(creneau, {'empruntId': empruntId});
      }
    });
  }
}
