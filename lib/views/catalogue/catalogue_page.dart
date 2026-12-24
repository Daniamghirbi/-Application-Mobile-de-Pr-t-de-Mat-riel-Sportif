import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/views/catalogue/materiel_page.dart';
import 'package:pretdematerielsportif/views/catalogue/reservation.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/widgets/materiel_card.dart';

class CataloguePage extends StatelessWidget {
  const CataloguePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MaterielCubit>();
    final state = context.watch<MaterielCubit>().state;
    final materiels = state.filtres;
    final visiteur = context.watch<AuthCubit>().state.membre == null;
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
                actions: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => ouvrirFiche(context, materiel),
                        child: const Text('Voir la fiche'),
                      ),
                    ),
                    if (!visiteur)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: materiel.empruntable
                              ? () => reserverMateriel(context, materiel)
                              : null,
                          child: const Text('Réserver'),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
