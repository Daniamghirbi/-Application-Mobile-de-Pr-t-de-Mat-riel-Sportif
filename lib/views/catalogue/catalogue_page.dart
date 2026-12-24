import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/models/emprunt.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/widgets/materiel_card.dart';

class CataloguePage extends StatelessWidget {
  const CataloguePage({super.key});

  Future<void> _reserver(BuildContext context, Materiel materiel) async {
    final cubit = context.read<EmpruntCubit>();
    final membre = context.read<AuthCubit>().state.membre!;
    try {
      final reserves = await cubit.joursReserves(materiel.id);
      if (!context.mounted) return;
      final aujourdhui = DateUtils.dateOnly(DateTime.now());
      final periode = await showDateRangePicker(
        context: context,
        firstDate: aujourdhui,
        lastDate: DateUtils.addDaysToDate(aujourdhui, 90),
        helpText: 'Dates du prêt (${Emprunt.dureeMaxJours} jours maximum)',
        selectableDayPredicate: (jour, _, _) =>
            !reserves.contains(jourId(jour)),
      );
      if (periode == null) return;
      await cubit.reserver(materiel, membre, periode.start, periode.end);
      if (context.mounted) showNotice(context, 'Demande de prêt enregistrée.');
    } catch (error) {
      if (context.mounted) showNotice(context, AuthCubit.messageFor(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MaterielCubit>();
    final state = context.watch<MaterielCubit>().state;
    final materiels = state.filtres;
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const TitleBlock(
            eyebrow: 'LE CATALOGUE DU CLUB',
            title: 'Du matériel pour chaque sport',
            subtitle: 'Trouvez l’équipement qu’il vous faut.',
          ),
          const SizedBox(height: 20),
          TextFormField(
            initialValue: state.recherche,
            onChanged: cubit.rechercher,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: 'Nom, référence, état…',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (final categorie in [null, ...categoriesMateriel])
                FilterChip(
                  label: Text(categorie ?? 'Tout'),
                  selected: state.categorie == categorie,
                  onSelected: (_) => cubit.filtrerCategorie(categorie),
                  showCheckmark: false,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final filtre in FiltreDisponibilite.values)
                ChoiceChip(
                  label: Text(filtre.libelle),
                  selected: state.disponibilite == filtre,
                  onSelected: (_) => cubit.filtrerDisponibilite(filtre),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (state.error != null)
            SurfaceCard(child: Text(AuthCubit.messageFor(state.error!)))
          else if (state.loading)
            const Center(child: CircularProgressIndicator())
          else if (materiels.isEmpty)
            const SurfaceCard(child: Text('Aucun matériel trouvé.'))
          else
            for (final materiel in materiels) ...[
              MaterielCard(
                materiel: materiel,
                actions: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: materiel.empruntable
                        ? () => _reserver(context, materiel)
                        : null,
                    child: const Text('Réserver'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
