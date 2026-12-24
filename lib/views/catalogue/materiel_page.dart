import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/views/catalogue/reservation.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/widgets/materiel_card.dart';

/// Ouvre la fiche en lui transmettant les cubits de l'écran appelant.
void ouvrirFiche(BuildContext context, Materiel materiel) {
  final membre = context.read<AuthCubit>().state.membre;
  final page = BlocProvider.value(
    value: context.read<MaterielCubit>(),
    child: MaterielPage(materiel: materiel),
  );
  final emprunts = membre == null ? null : context.read<EmpruntCubit>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => emprunts == null
          ? page
          : BlocProvider.value(value: emprunts, child: page),
    ),
  );
}

/// Fiche matériel : détails, caractéristiques et disponibilité.
class MaterielPage extends StatefulWidget {
  const MaterielPage({super.key, required this.materiel});
  final Materiel materiel;

  @override
  State<MaterielPage> createState() => _MaterielPageState();
}

class _MaterielPageState extends State<MaterielPage> {
  late final bool _membre = context.read<AuthCubit>().state.membre != null;
  Future<Set<String>>? _reserves;

  @override
  void initState() {
    super.initState();
    _chargerReserves();
  }

  /// Les créneaux ne sont lisibles qu'avec un compte.
  void _chargerReserves() {
    if (!_membre) return;
    _reserves = context.read<EmpruntCubit>().joursReserves(widget.materiel.id);
  }

  Future<void> _reserver(Materiel materiel) async {
    await reserverMateriel(context, materiel);
    if (mounted) setState(_chargerReserves);
  }

  Future<void> _signaler(Materiel materiel) async {
    final cubit = context.read<MaterielCubit>();
    final uid = context.read<AuthCubit>().state.membre!.uid;
    final description = await showDialog<String>(
      context: context,
      builder: (_) => const _DefautDialog(),
    );
    if (description == null) return;
    var message = 'Merci, le défaut a été transmis au responsable.';
    try {
      await cubit.signalerDefaut(
        materiel,
        membreId: uid,
        description: description,
      );
    } catch (error) {
      message = AuthCubit.messageFor(error);
    }
    if (mounted) showNotice(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final materiel = context.watch<MaterielCubit>().state.items.firstWhere(
      (m) => m.id == widget.materiel.id,
      orElse: () => widget.materiel,
    );
    final libre = materiel.empruntable;
    return Scaffold(
      appBar: AppBar(title: const Text('Fiche matériel')),
      body: SafeArea(
        child: PageFrame(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: context.teinteVerte,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  iconeCategorie(materiel.categorie),
                  size: 76,
                  color: context.accent,
                ),
              ),
              const SizedBox(height: 20),
              TitleBlock(
                eyebrow: materiel.categorie.toUpperCase(),
                title: materiel.nom,
                subtitle: materiel.description.isEmpty
                    ? 'Aucune description.'
                    : materiel.description,
              ),
              const SizedBox(height: 22),
              const SectionHeading(title: 'Caractéristiques', trailing: ''),
              const SizedBox(height: 10),
              SurfaceCard(
                child: Column(
                  children: [
                    _Ligne('Référence', materiel.reference),
                    _Ligne('Catégorie', materiel.categorie),
                    _Ligne('État', materiel.etat.libelle),
                    if (materiel.dateAjout != null)
                      _Ligne('Ajouté le', formatDate(materiel.dateAjout!)),
                    _Ligne('Emprunté', '${materiel.nbEmprunts} fois'),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SectionHeading(
                title: 'Disponibilité',
                trailing: libre ? 'Disponible au prêt' : 'Indisponible',
              ),
              const SizedBox(height: 10),
              if (libre && _membre) _Disponibilite(reserves: _reserves!),
              if (!_membre)
                const SurfaceCard(
                  child: Text(
                    'Connectez-vous pour voir les dates libres et réserver.',
                  ),
                ),
              if (_membre) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: libre ? () => _reserver(materiel) : null,
                  icon: const Icon(Icons.event_available_rounded, size: 18),
                  label: const Text('Réserver'),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _signaler(materiel),
                  icon: const Icon(Icons.report_problem_outlined, size: 18),
                  label: const Text('Signaler un défaut'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne(this.libelle, this.valeur);
  final String libelle, valeur;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(libelle, style: TextStyle(color: context.muted)),
        ),
        Text(
          valeur,
          style: TextStyle(color: context.ink, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Les 14 prochains jours : vert libre, barré réservé.
class _Disponibilite extends StatelessWidget {
  const _Disponibilite({required this.reserves});
  final Future<Set<String>> reserves;

  @override
  Widget build(BuildContext context) => FutureBuilder<Set<String>>(
    future: reserves,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return SurfaceCard(child: Text(AuthCubit.messageFor(snapshot.error!)));
      }
      final jours = snapshot.data;
      if (jours == null) {
        return const Center(child: CircularProgressIndicator());
      }
      final debut = DateUtils.dateOnly(DateTime.now());
      return SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < 14; i++)
                  _Jour(
                    date: DateUtils.addDaysToDate(debut, i),
                    reserve: jours.contains(
                      jourId(DateUtils.addDaysToDate(debut, i)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Vert : libre. Gris barré : déjà réservé.',
              style: TextStyle(color: context.muted, fontSize: 12),
            ),
          ],
        ),
      );
    },
  );
}

class _Jour extends StatelessWidget {
  const _Jour({required this.date, required this.reserve});
  final DateTime date;
  final bool reserve;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${formatDate(date)}, ${reserve ? 'réservé' : 'libre'}',
    excludeSemantics: true,
    child: Container(
      width: 46,
      padding: const EdgeInsets.symmetric(vertical: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: reserve ? context.champ : context.teinteVerte,
        border: Border.all(color: context.bordure),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        formatDate(date).substring(0, 5),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: reserve ? context.muted : context.accent,
          decoration: reserve ? TextDecoration.lineThrough : null,
        ),
      ),
    ),
  );
}

class _DefautDialog extends StatefulWidget {
  const _DefautDialog();

  @override
  State<_DefautDialog> createState() => _DefautDialogState();
}

class _DefautDialogState extends State<_DefautDialog> {
  final _description = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Signaler un défaut'),
    content: TextField(
      controller: _description,
      autofocus: true,
      minLines: 2,
      maxLines: 4,
      maxLength: 500,
      decoration: const InputDecoration(labelText: 'Décrivez le problème'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      ValueListenableBuilder(
        valueListenable: _description,
        builder: (context, valeur, _) => FilledButton(
          onPressed: valeur.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, valeur.text.trim()),
          child: const Text('Envoyer'),
        ),
      ),
    ],
  );
}
