import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/utils/firebase_config.dart';
import 'package:pretdematerielsportif/services/auth_service.dart';
import 'package:pretdematerielsportif/services/firestore_service.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/views/app_shell.dart';
import 'package:pretdematerielsportif/views/admin/maintenance_page.dart';

class AdminGate extends StatefulWidget {
  const AdminGate({super.key});

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  late final Future<bool> _access = AuthService.hasAdminRole();

  @override
  Widget build(BuildContext context) {
    // Keep the dashboard visible for UI preview before Firebase is configured.
    if (!FirebaseConfig.isConfigured) return const AdminDashboardPage();
    return FutureBuilder<bool>(
      future: _access,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data == true) return const AdminDashboardPage();
        return PageFrame(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: SurfaceCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline, color: kGreen, size: 36),
                    const SizedBox(height: 12),
                    const Text(
                      'Accès réservé à l’administrateur',
                      style: TextStyle(
                        color: kInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Le rôle admin doit être attribué au compte dans Firebase.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => openTab(context, 0),
                      child: const Text('Retour à l’accueil'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        Icons.inventory_2_outlined,
        'Inventaire',
        'Ajouter, modifier, importer/exporter',
      ),
      (
        Icons.people_outline_rounded,
        'Membres',
        'Valider les inscriptions et gérer les accès',
      ),
      (
        Icons.swap_horiz_rounded,
        'Prêts',
        'Gérer les prêts et consulter les statistiques',
      ),
      (
        Icons.build_outlined,
        'Maintenance',
        'Suivre les réparations et l’état du matériel',
      ),
      (
        Icons.rate_review_outlined,
        'Contenu',
        'Modérer les avis et les messages',
      ),
    ];
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const TitleBlock(
            eyebrow: 'GESTION DU CLUB',
            title: 'Tableau de bord admin',
            subtitle: 'Vue d’ensemble du matériel et des activités du club.',
          ),
          const SizedBox(height: 18),
          const _AdminOverview(),
          const SizedBox(height: 22),
          const SectionHeading(
            title: 'Fiches des prêts',
            trailing: 'Membre · matériel · dates',
          ),
          const SizedBox(height: 10),
          const _AdminLoanRecords(),
          const SizedBox(height: 22),
          const SectionHeading(
            title: 'Outils de gestion',
            trailing: 'Administration',
          ),
          const SizedBox(height: 10),
          for (final action in actions) ...[
            _AdminAction(
              icon: action.$1,
              title: action.$2,
              detail: action.$3,
              onTap: () {
                if (action.$2 == 'Maintenance') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MaintenanceManagementPage(),
                    ),
                  );
                } else {
                  showNotice(context, '${action.$2} · action de démonstration');
                }
              },
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: () =>
                showNotice(context, 'Rapport d’utilisation (démo)'),
            icon: const Icon(Icons.download_outlined),
            label: const Text('Générer le rapport d’utilisation'),
          ),
        ],
      ),
    );
  }
}

class _AdminOverview extends StatelessWidget {
  const _AdminOverview();

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(
    BuildContext context,
  ) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirestoreService.watchLoans(),
    builder: (context, loanSnapshot) {
      if (loanSnapshot.hasError) {
        return SurfaceCard(
          child: Text('Erreur de lecture des prêts : ${loanSnapshot.error}'),
        );
      }
      if (!loanSnapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final loans = loanSnapshot.data!.docs
          .map((doc) => Emprunt.fromMap(doc.id, doc.data()))
          .toList();
      final pendingLoans = loans
          .where((loan) => loan.statut.toLowerCase() == 'en attente')
          .toList();
      final activeLoans = loans.where((loan) {
        return [
          'approuvé',
          'actif',
          'emprunté',
          'en cours',
        ].contains(loan.statut.toLowerCase());
      }).toList();
      final overdueLoans = activeLoans
          .where((loan) => loan.dateRetourPrevue.isBefore(DateTime.now()))
          .toList();

      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirestoreService.watchMembers(),
        builder: (context, memberSnapshot) {
          if (memberSnapshot.hasError) {
            return SurfaceCard(
              child: Text(
                'Erreur de lecture des membres : ${memberSnapshot.error}',
              ),
            );
          }
          if (!memberSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeMembers = memberSnapshot.data!.docs.where((document) {
            return (document.data()['statut'] as String? ?? '').toLowerCase() ==
                'actif';
          }).length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final count = constraints.maxWidth > 760
                      ? 3
                      : constraints.maxWidth > 500
                      ? 2
                      : 1;
                  final width =
                      (constraints.maxWidth - (count - 1) * 12) / count;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.sports_soccer_rounded,
                          value: '${activeLoans.length}',
                          label: 'Prêts actifs',
                          tint: const Color(0xFFE6F3E8),
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.groups_outlined,
                          value: '$activeMembers',
                          label: 'Membres actifs',
                          tint: const Color(0xFFE8EAFE),
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.bookmark_border_rounded,
                          value: '${pendingLoans.length}',
                          label: 'Demandes en attente',
                          tint: const Color(0xFFFFF1DF),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              SectionHeading(
                title: 'Alertes à traiter',
                trailing:
                    '${pendingLoans.length + overdueLoans.length} en attente',
              ),
              const SizedBox(height: 10),
              if (pendingLoans.isEmpty && overdueLoans.isEmpty)
                const SurfaceCard(child: Text('Aucune alerte à traiter.')),
              for (final loan in pendingLoans) ...[
                _AdminAlert(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Demande à valider',
                  detail:
                      '${loan.membreNom} · ${loan.materielNom} · demande du ${_date(loan.datePret)}',
                  color: kGreen,
                ),
                const SizedBox(height: 8),
              ],
              for (final loan in overdueLoans) ...[
                _AdminAlert(
                  icon: Icons.schedule_rounded,
                  title: 'Retour en retard',
                  detail:
                      '${loan.membreNom} · ${loan.materielNom} · échéance ${_date(loan.dateRetourPrevue)}',
                  color: const Color(0xFFB56A2A),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      );
    },
  );
}

class _AdminLoanRecords extends StatelessWidget {
  const _AdminLoanRecords();

  @override
  Widget build(BuildContext context) {
    if (!FirebaseConfig.isConfigured) {
      return const SurfaceCard(
        child: Text(
          'Configurez Firebase pour afficher les fiches de prêts enregistrées.',
          style: TextStyle(color: kMuted),
        ),
      );
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreService.watchLoans(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SurfaceCard(
            child: Text('Erreur de lecture des prêts : ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const SurfaceCard(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final loans = snapshot.data!.docs;
        if (loans.isEmpty) {
          return const SurfaceCard(
            child: Text(
              'Aucun prêt enregistré.',
              style: TextStyle(color: kMuted),
            ),
          );
        }
        return Column(
          children: [
            for (final loan in loans) ...[
              _AdminLoanCard(id: loan.id, data: loan.data()),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _AdminLoanCard extends StatelessWidget {
  const _AdminLoanCard({required this.id, required this.data});
  final String id;
  final Map<String, dynamic> data;

  Future<void> _changeStatus(BuildContext context, String status) async {
    try {
      await FirestoreService.updateLoanStatus(loanId: id, status: status);
      if (context.mounted) showNotice(context, 'Statut du prêt mis à jour.');
    } catch (error) {
      if (context.mounted) {
        showNotice(context, 'Échec de la mise à jour : $error');
      }
    }
  }

  String _date(Object? value) {
    DateTime? date;
    if (value is Timestamp) date = value.toDate();
    if (value is DateTime) date = value;
    if (date == null) return '—';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data['membreNom'] as String? ?? 'Membre',
          style: const TextStyle(color: kInk, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${data['membreTelephone'] ?? ''} · ${data['materielNom'] ?? 'Matériel'}',
          style: const TextStyle(color: kMuted, fontSize: 12),
        ),
        const SizedBox(height: 5),
        Text(
          'Prêt : ${_date(data['datePret'])}    Retour prévu : ${_date(data['dateRetourPrevue'])}',
          style: const TextStyle(color: kMuted, fontSize: 11),
        ),
        const SizedBox(height: 5),
        Text(
          'Statut : ${data['statut'] ?? 'en attente'}',
          style: const TextStyle(
            color: kGreen,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
        if (data['statut'] == 'en attente') ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => _changeStatus(context, 'approuvé'),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Valider'),
              ),
              TextButton.icon(
                onPressed: () => _changeStatus(context, 'refusé'),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Refuser'),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

class _AdminMetric extends StatelessWidget {
  const _AdminMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
  });
  final IconData icon;
  final String value, label;
  final Color tint;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: kGreen),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: kInk,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: const TextStyle(color: kMuted, fontSize: 11)),
          ],
        ),
      ],
    ),
  );
}

class _AdminAlert extends StatelessWidget {
  const _AdminAlert({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
  });
  final IconData icon;
  final String title, detail;
  final Color color;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: kInk,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(detail, style: const TextStyle(color: kMuted, fontSize: 11)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AdminAction extends StatelessWidget {
  const _AdminAction({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final IconData icon;
  final String title, detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Icon(icon, color: kGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: kInk,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(color: kMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: kMuted),
        ],
      ),
    ),
  );
}
