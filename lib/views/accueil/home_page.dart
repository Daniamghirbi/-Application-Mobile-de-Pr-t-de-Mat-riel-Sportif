import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/views/catalogue/materiel_page.dart';
import 'package:pretdematerielsportif/models/evenement_sportif.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/view_models/evenement_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/widgets/materiel_card.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/views/app_shell.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final membre = context.watch<AuthCubit>().state.membre;
    final emprunts = context.watch<EmpruntCubit>().state;
    final populaires = context.watch<MaterielCubit>().state.populaires;
    context.watch<EvenementCubit>();
    final evenements = context.read<EvenementCubit>().aVenir(DateTime.now());
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(30, 28, 30, 40),
        children: [
          Text(
            MaterialLocalizations.of(
              context,
            ).formatFullDate(DateTime.now()).toUpperCase(),
            style: TextStyle(
              color: context.muted,
              letterSpacing: 1.1,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bienvenue ${membre?.nom ?? ''} 👋',
            style: TextStyle(
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: context.ink,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Prêt à bouger ? Voici votre espace sportif.',
            style: TextStyle(color: context.muted, fontSize: 15),
          ),
          const SizedBox(height: 24),
          _HeroCard(onExplore: () => openTab(context, 1)),
          const SizedBox(height: 26),
          const SectionHeading(title: 'Votre activité', trailing: ''),
          const SizedBox(height: 13),
          LayoutBuilder(
            builder: (context, constraints) {
              final count = constraints.maxWidth > 720 ? 3 : 1;
              final width = (constraints.maxWidth - (count - 1) * 13) / count;
              return Wrap(
                spacing: 13,
                runSpacing: 13,
                children: [
                  SizedBox(
                    width: width,
                    child: _StatCard(
                      icon: Icons.inventory_2_outlined,
                      number: '${emprunts.enCours.length}',
                      label: 'Emprunts en cours',
                      tint: context.teinteVerte,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _StatCard(
                      icon: Icons.event_outlined,
                      number: '${evenements.length}',
                      label: 'Événements à venir',
                      tint: context.teinteOrange,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _StatCard(
                      icon: Icons.bookmark_border_rounded,
                      number: '${emprunts.enAttente.length}',
                      label: 'Réservations en attente',
                      tint: context.teinteBleue,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 27),
          if (populaires.isNotEmpty) ...[
            const SectionHeading(title: 'Matériel populaire', trailing: ''),
            const SizedBox(height: 13),
            _EquipmentRow((state) => state.populaires),
            const SizedBox(height: 17),
          ],
          const SectionHeading(title: 'Nouveautés', trailing: ''),
          const SizedBox(height: 13),
          _EquipmentRow((state) => state.nouveautes),
          const SizedBox(height: 24),
          if (evenements.isNotEmpty) _NextEventCard(event: evenements.first),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onExplore});
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(27),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF146A43), Color(0xFF22895A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'LA VIE DU CLUB, SIMPLIFIÉE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      letterSpacing: .9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Le bon matériel.\nLe bon moment.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 27,
                    height: 1.16,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Réservez, empruntez et retrouvez la communauté.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .82),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onExplore,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: const Text('Explorer le matériel'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: context.accent,
                  ),
                ),
              ],
            ),
          ),
          if (MediaQuery.sizeOf(context).width > 620) ...[
            const SizedBox(width: 18),
            Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sports_handball_rounded,
                color: Colors.white,
                size: 74,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.number,
    required this.label,
    required this.tint,
  });
  final IconData icon;
  final String number;
  final String label;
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
          child: Icon(icon, color: context.accent, size: 21),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: TextStyle(
                  color: context.ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: TextStyle(color: context.muted, fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _NextEventCard extends StatelessWidget {
  const _NextEventCard({required this.event});
  final EvenementSportif event;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: context.teinteOrange,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.emoji_events_outlined, color: context.orange),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PROCHAIN RENDEZ-VOUS',
                style: TextStyle(
                  color: context.muted,
                  fontSize: 10,
                  letterSpacing: .7,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${event.titre} · ${formatDate(event.date)}',
                style: TextStyle(
                  color: context.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.arrow_forward_ios_rounded, size: 15, color: context.muted),
      ],
    ),
  );
}

class _EquipmentRow extends StatelessWidget {
  const _EquipmentRow(this.choix);
  final List<Materiel> Function(MaterielState state) choix;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MaterielCubit>().state;
    if (state.loading) return const Center(child: CircularProgressIndicator());
    final materiels = choix(state);
    if (materiels.isEmpty) {
      return const SurfaceCard(child: Text('Aucun matériel disponible.'));
    }
    return Column(
      children: [
        for (final materiel in materiels) ...[
          InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () => ouvrirFiche(context, materiel),
            child: SurfaceCard(
              child: Row(
                children: [
                  Icon(
                    iconeCategorie(materiel.categorie),
                    color: context.accent,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(materiel.nom)),
                  Text(
                    materiel.etat.libelle,
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
