import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/utils/firebase_config.dart';
import 'package:pretdematerielsportif/services/firestore_service.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';

class LoansPage extends StatelessWidget {
  const LoansPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    child: ListView(
      padding: const EdgeInsets.all(28),
      children: [
        const TitleBlock(
          eyebrow: 'VOTRE MATÉRIEL',
          title: 'Emprunts & réservations',
          subtitle: 'Suivez vos prêts et retrouvez les dates de retour.',
        ),
        const SizedBox(height: 20),
        const _LoansFromFirestore(),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () =>
              showNotice(context, 'Ouverture du lecteur QR (démo)'),
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: const Text('Scanner un QR code pour le retour'),
        ),
      ],
    ),
  );
}

class _LoansFromFirestore extends StatelessWidget {
  const _LoansFromFirestore();

  @override
  Widget build(BuildContext context) {
    if (!FirebaseConfig.isConfigured) {
      return const SurfaceCard(
        child: Text(
          'La connexion Firebase est requise pour afficher vos prêts.',
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreService.watchMemberLoans(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SurfaceCard(
            child: Text('Impossible de charger vos prêts : ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final loans =
            snapshot.data!.docs
                .map((doc) => Emprunt.fromMap(doc.id, doc.data()))
                .toList()
              ..sort((a, b) => b.datePret.compareTo(a.datePret));
        final pendingLoans = loans
            .where((loan) => loan.statut.toLowerCase() == 'en attente')
            .toList();
        final activeLoans = loans
            .where(
              (loan) => ![
                'en attente',
                'refusé',
                'retourné',
              ].contains(loan.statut.toLowerCase()),
            )
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeading(
              title: 'Emprunts en cours',
              trailing:
                  '${activeLoans.length} élément${activeLoans.length == 1 ? '' : 's'}',
            ),
            const SizedBox(height: 12),
            if (activeLoans.isEmpty)
              const SurfaceCard(
                child: Text('Aucun emprunt accepté pour le moment.'),
              )
            else
              for (var i = 0; i < activeLoans.length; i++) ...[
                _MemberLoanRecord(loan: activeLoans[i]),
                if (i < activeLoans.length - 1) const SizedBox(height: 12),
              ],
            const SizedBox(height: 23),
            SectionHeading(
              title: 'Réservations en attente',
              trailing:
                  '${pendingLoans.length} demande${pendingLoans.length == 1 ? '' : 's'}',
            ),
            const SizedBox(height: 12),
            if (pendingLoans.isEmpty)
              const SurfaceCard(child: Text('Aucune demande en attente.'))
            else
              for (var i = 0; i < pendingLoans.length; i++) ...[
                _MemberLoanRecord(loan: pendingLoans[i]),
                if (i < pendingLoans.length - 1) const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}

class _MemberLoanRecord extends StatelessWidget {
  const _MemberLoanRecord({required this.loan});
  final Emprunt loan;

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (loan.statut.toLowerCase()) {
      'approuvé' || 'actif' || 'retourné' => kGreen,
      'refusé' || 'en retard' => const Color(0xFFB5473B),
      _ => const Color(0xFFB56A2A),
    };
    return SurfaceCard(
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFE6F3E8),
            child: Icon(Icons.sports_outlined, color: kGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loan.materielNom,
                  style: const TextStyle(
                    color: kInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Demandé le ${_date(loan.datePret)} · retour prévu le ${_date(loan.dateRetourPrevue)}',
                  style: const TextStyle(color: kMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              loan.statut,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
