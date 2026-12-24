import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/widgets/emprunt_item.dart';

class LoansPage extends StatelessWidget {
  const LoansPage({super.key});

  List<Widget> _section(String titre, List<Emprunt> emprunts, String vide) => [
    SectionHeading(title: titre, trailing: '${emprunts.length}'),
    const SizedBox(height: 12),
    if (emprunts.isEmpty) SurfaceCard(child: Text(vide)),
    for (final emprunt in emprunts) ...[
      EmpruntItem(key: ValueKey(emprunt.id), emprunt: emprunt),
      const SizedBox(height: 12),
    ],
    const SizedBox(height: 16),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EmpruntCubit>().state;
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const TitleBlock(
            eyebrow: 'VOTRE MATÉRIEL',
            title: 'Emprunts & réservations',
            subtitle: 'Suivez vos prêts et retrouvez les dates de retour.',
          ),
          const SizedBox(height: 20),
          if (state.error != null)
            SurfaceCard(child: Text(AuthCubit.messageFor(state.error!)))
          else if (state.loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            ..._section('En cours', state.enCours, 'Aucun emprunt en cours.'),
            ..._section('En attente', state.enAttente, 'Aucune demande.'),
            ..._section('Historique', state.historique, 'Aucun historique.'),
          ],
        ],
      ),
    );
  }
}
