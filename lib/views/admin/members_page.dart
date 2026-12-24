import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/membre_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

/// Activation et suspension des comptes membres.
class MembersPage extends StatelessWidget {
  const MembersPage({super.key});

  Future<void> _changer(BuildContext context, MembreSportif membre) async {
    final statut = membre.estActif ? StatutMembre.suspendu : StatutMembre.actif;
    var message = '${membre.nom} : ${statut.valeur}.';
    try {
      await context.read<MembreCubit>().changerStatut(membre, statut);
    } catch (error) {
      message = AuthCubit.messageFor(error);
    }
    if (context.mounted) showNotice(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MembreCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Membres')),
      body: PageFrame(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (state.error != null)
              SurfaceCard(child: Text(AuthCubit.messageFor(state.error!)))
            else if (state.loading)
              const Center(child: CircularProgressIndicator()),
            for (final membre in state.items) ...[
              SurfaceCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            membre.nom,
                            style: TextStyle(
                              color: context.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${membre.email}\n${membre.telephone} · ${membre.statut.valeur}',
                            style: TextStyle(
                              color: context.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Un administrateur ne peut pas se bloquer lui-même.
                    if (membre.estAdmin)
                      const Text('Admin')
                    else
                      TextButton(
                        onPressed: () => _changer(context, membre),
                        child: Text(membre.estActif ? 'Suspendre' : 'Activer'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
