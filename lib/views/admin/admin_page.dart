import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/services/maintenance_service.dart';
import 'package:pretdematerielsportif/view_models/maintenance_cubit.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/view_models/liste_cubit.dart';
import 'package:pretdematerielsportif/view_models/membre_cubit.dart';
import 'package:pretdematerielsportif/views/admin/members_page.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/widgets/emprunt_item.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/views/admin/inventory_page.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/models/maintenance.dart';
import 'package:pretdematerielsportif/views/app_shell.dart';
import 'package:pretdematerielsportif/views/admin/maintenance_page.dart';

class AdminGate extends StatelessWidget {
  const AdminGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthCubit>().state.isAdmin) {
      return BlocProvider(
        create: (context) =>
            MaintenanceCubit(context.read<MaintenanceService>()),
        child: const AdminDashboardPage(),
      );
    }
    return PageFrame(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: SurfaceCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, color: context.accent, size: 36),
                const SizedBox(height: 12),
                Text(
                  'Accès réservé à l’administrateur',
                  style: TextStyle(
                    color: context.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Le rôle admin doit être attribué au compte dans Firebase.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.muted, fontSize: 12),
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
        'Ajouter, modifier ou supprimer du matériel',
      ),
      (
        Icons.people_outline_rounded,
        'Membres',
        'Activer ou suspendre les comptes',
      ),
      (
        Icons.build_outlined,
        'Maintenance',
        'Suivre les réparations et l’état du matériel',
      ),
      (Icons.rate_review_outlined, 'Messages', 'Modérer la messagerie du club'),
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
                if (action.$2 == 'Inventaire') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<MaterielCubit>(),
                        child: const InventoryPage(),
                      ),
                    ),
                  );
                } else if (action.$2 == 'Maintenance') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider(
                        create: (context) => MaintenanceCubit(
                          context.read<MaintenanceService>(),
                        ),
                        child: const MaintenanceManagementPage(),
                      ),
                    ),
                  );
                } else if (action.$2 == 'Membres') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<MembreCubit>(),
                        child: const MembersPage(),
                      ),
                    ),
                  );
                } else {
                  openTab(context, 4);
                }
              },
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 14),
          const _AdminOverview(),
          const SizedBox(height: 22),
          const SectionHeading(
            title: 'Fiches des prêts',
            trailing: 'Membre · matériel · dates',
          ),
          const SizedBox(height: 10),
          const _AdminLoanRecords(),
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
  Widget build(BuildContext context) => BlocBuilder<EmpruntCubit, EmpruntState>(
    builder: (context, state) {
      if (state.error != null) {
        return SurfaceCard(child: Text(AuthCubit.messageFor(state.error!)));
      }
      if (state.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      final loans = state.tous;
      final defauts = context
          .watch<MaintenanceCubit>()
          .state
          .items
          .where((m) => m.aTraiter)
          .toList();
      final prolongations = loans.where((l) => l.prolongationATraiter).toList();
      final nbAlertes =
          loans
              .where(
                (l) =>
                    l.statut == StatutEmprunt.enAttente ||
                    l.enRetard(DateTime.now()),
              )
              .length +
          defauts.length +
          prolongations.length;
      final pendingLoans = loans
          .where((loan) => loan.statut == StatutEmprunt.enAttente)
          .toList();
      final activeLoans = loans
          .where((loan) => loan.statut == StatutEmprunt.emprunte)
          .toList();
      final overdueLoans = activeLoans
          .where((loan) => loan.enRetard(DateTime.now()))
          .toList();

      return BlocBuilder<MembreCubit, ListeState<MembreSportif>>(
        builder: (context, membres) {
          if (membres.error != null) {
            return SurfaceCard(
              child: Text(AuthCubit.messageFor(membres.error!)),
            );
          }
          if (membres.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final activeMembers = membres.items.where((m) => m.estActif).length;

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
                          tint: context.teinteVerte,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.groups_outlined,
                          value: '$activeMembers',
                          label: 'Membres actifs',
                          tint: context.teinteBleue,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.bookmark_border_rounded,
                          value: '${pendingLoans.length}',
                          label: 'Demandes en attente',
                          tint: context.teinteOrange,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              SectionHeading(
                title: 'Alertes à traiter',
                trailing: '$nbAlertes en attente',
              ),
              const SizedBox(height: 10),
              if (nbAlertes == 0)
                const SurfaceCard(child: Text('Aucune alerte à traiter.')),
              for (final loan in pendingLoans) ...[
                _AdminAlert(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Demande à valider',
                  detail:
                      '${loan.membreNom} · ${loan.materielNom} · demande du ${_date(loan.datePret)}',
                  color: context.accent,
                ),
                const SizedBox(height: 8),
              ],
              for (final loan in prolongations) ...[
                _AdminAlert(
                  icon: Icons.more_time_rounded,
                  title: 'Prolongation à traiter',
                  detail:
                      '${loan.membreNom} · ${loan.materielNom} · jusqu’au ${_date(loan.prolongationDemandee!)}',
                  color: context.accent,
                ),
                const SizedBox(height: 8),
              ],
              for (final Maintenance defaut in defauts) ...[
                _AdminAlert(
                  icon: Icons.report_problem_outlined,
                  title: 'Défaut signalé',
                  detail: '${defaut.materielNom} · ${defaut.description}',
                  color: context.orange,
                ),
                const SizedBox(height: 8),
              ],
              for (final loan in overdueLoans) ...[
                _AdminAlert(
                  icon: Icons.schedule_rounded,
                  title: 'Retour en retard',
                  detail:
                      '${loan.membreNom} · ${loan.materielNom} · échéance ${_date(loan.dateRetourPrevue)}',
                  color: context.orange,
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
    final emprunts = context.watch<EmpruntCubit>().state.tous;
    if (emprunts.isEmpty) {
      return const SurfaceCard(child: Text('Aucun prêt enregistré.'));
    }
    return Column(
      children: [
        for (final emprunt in emprunts) ...[
          EmpruntItem(key: ValueKey(emprunt.id), emprunt: emprunt, admin: true),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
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
          child: Icon(icon, color: context.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: context.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: TextStyle(color: context.muted, fontSize: 11)),
            ],
          ),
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
                style: TextStyle(
                  color: context.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: TextStyle(color: context.muted, fontSize: 11),
              ),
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
          Icon(icon, color: context.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: TextStyle(color: context.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.muted),
        ],
      ),
    ),
  );
}
