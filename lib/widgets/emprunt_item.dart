import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

/// Carte d'un prêt. [admin] affiche le membre et les actions de gestion.
class EmpruntItem extends StatefulWidget {
  const EmpruntItem({super.key, required this.emprunt, this.admin = false});
  final Emprunt emprunt;
  final bool admin;

  @override
  State<EmpruntItem> createState() => _EmpruntItemState();
}

class _EmpruntItemState extends State<EmpruntItem> {
  bool _busy = false;

  List<(String, StatutEmprunt)> get _actions =>
      switch ((widget.admin, widget.emprunt.statut)) {
        (true, StatutEmprunt.enAttente) => [
          ('Valider', StatutEmprunt.approuve),
          ('Refuser', StatutEmprunt.refuse),
        ],
        (true, StatutEmprunt.approuve) => [
          ('Remettre au membre', StatutEmprunt.emprunte),
          ('Refuser', StatutEmprunt.refuse),
        ],
        (true, StatutEmprunt.emprunte) => [
          ('Confirmer le retour', StatutEmprunt.retourne),
        ],
        (false, StatutEmprunt.enAttente) => [
          ('Annuler la demande', StatutEmprunt.annule),
        ],
        _ => [],
      };

  Future<void> _changer(StatutEmprunt statut) => _lancer(
    () => context.read<EmpruntCubit>().changerStatut(widget.emprunt, statut),
    'Prêt ${statut.libelle}.',
  );

  Future<void> _demanderProlongation() async {
    final cubit = context.read<EmpruntCubit>();
    final retour = DateUtils.dateOnly(widget.emprunt.dateRetourPrevue);
    final date = await showDatePicker(
      context: context,
      firstDate: DateUtils.addDaysToDate(retour, 1),
      lastDate: DateUtils.addDaysToDate(retour, Emprunt.prolongationMaxJours),
      initialDate: DateUtils.addDaysToDate(retour, 1),
      helpText: 'Nouvelle date de retour',
    );
    if (date == null || !mounted) return;
    await _lancer(
      () => cubit.demanderProlongation(widget.emprunt, date),
      'Demande de prolongation envoyée.',
    );
  }

  Future<void> _repondreProlongation({required bool accepter}) => _lancer(
    () => context.read<EmpruntCubit>().repondreProlongation(
      widget.emprunt,
      accepter: accepter,
    ),
    accepter ? 'Prêt prolongé.' : 'Prolongation refusée.',
  );

  Future<void> _lancer(Future<void> Function() action, String succes) async {
    setState(() => _busy = true);
    var message = succes;
    try {
      await action();
    } catch (error) {
      message = AuthCubit.messageFor(error);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showNotice(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final emprunt = widget.emprunt;
    final retard = emprunt.enRetard(DateTime.now());
    final couleur = switch (emprunt.statut) {
      _ when retard => context.rouge,
      StatutEmprunt.refuse || StatutEmprunt.annule => context.rouge,
      StatutEmprunt.enAttente => context.orange,
      _ => context.accent,
    };
    final retour = emprunt.dateRetourEffective;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            emprunt.materielNom,
            style: TextStyle(color: context.ink, fontWeight: FontWeight.w700),
          ),
          if (widget.admin)
            Text(
              '${emprunt.membreNom} · ${emprunt.membreTelephone}',
              style: TextStyle(color: context.muted, fontSize: 12),
            ),
          const SizedBox(height: 4),
          Text(
            'Du ${formatDate(emprunt.datePret)} au ${formatDate(emprunt.dateRetourPrevue)}'
            '${retour == null ? '' : ' · rendu le ${formatDate(retour)}'}',
            style: TextStyle(color: context.muted, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            retard ? 'en retard' : emprunt.statut.libelle,
            style: TextStyle(
              color: couleur,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          if (emprunt.prolongationATraiter) ...[
            const SizedBox(height: 6),
            Text(
              'Prolongation demandée jusqu’au ${formatDate(emprunt.prolongationDemandee!)}',
              style: TextStyle(color: context.orange, fontSize: 12),
            ),
            if (widget.admin)
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _repondreProlongation(accepter: true),
                    child: const Text('Accorder'),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _repondreProlongation(accepter: false),
                    child: const Text('Refuser la prolongation'),
                  ),
                ],
              ),
          ],
          if (!widget.admin && emprunt.prolongeable)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _busy ? null : _demanderProlongation,
                child: const Text('Demander une prolongation'),
              ),
            ),
          if (_actions.isNotEmpty)
            Wrap(
              spacing: 8,
              children: [
                for (final (libelle, statut) in _actions)
                  TextButton(
                    onPressed: _busy ? null : () => _changer(statut),
                    child: Text(libelle),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
