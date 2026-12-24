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
        (true, StatutEmprunt.enAttente) => const [
          ('Valider', StatutEmprunt.approuve),
          ('Refuser', StatutEmprunt.refuse),
        ],
        (true, StatutEmprunt.approuve) => const [
          ('Remettre au membre', StatutEmprunt.emprunte),
          ('Refuser', StatutEmprunt.refuse),
        ],
        (true, StatutEmprunt.emprunte) => const [
          ('Confirmer le retour', StatutEmprunt.retourne),
        ],
        (false, StatutEmprunt.enAttente) => const [
          ('Annuler la demande', StatutEmprunt.annule),
        ],
        _ => const [],
      };

  Future<void> _changer(StatutEmprunt statut) async {
    setState(() => _busy = true);
    var message = 'Prêt ${statut.libelle}.';
    try {
      await context.read<EmpruntCubit>().changerStatut(widget.emprunt, statut);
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
      _ when retard => const Color(0xFFB5473B),
      StatutEmprunt.refuse || StatutEmprunt.annule => const Color(0xFFB5473B),
      StatutEmprunt.enAttente => const Color(0xFFB56A2A),
      _ => kGreen,
    };
    final retour = emprunt.dateRetourEffective;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            emprunt.materielNom,
            style: const TextStyle(color: kInk, fontWeight: FontWeight.w700),
          ),
          if (widget.admin)
            Text(
              '${emprunt.membreNom} · ${emprunt.membreTelephone}',
              style: const TextStyle(color: kMuted, fontSize: 12),
            ),
          const SizedBox(height: 4),
          Text(
            'Du ${formatDate(emprunt.datePret)} au ${formatDate(emprunt.dateRetourPrevue)}'
            '${retour == null ? '' : ' · rendu le ${formatDate(retour)}'}',
            style: const TextStyle(color: kMuted, fontSize: 12),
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
