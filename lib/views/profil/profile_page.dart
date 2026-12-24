import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/utils/validators.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/widgets/emprunt_item.dart';

class MemberProfilePage extends StatelessWidget {
  const MemberProfilePage({super.key});

  Future<void> _modifier(BuildContext context, MembreSportif membre) async {
    final cubit = context.read<AuthCubit>();
    final saisie =
        await showDialog<
          ({String nom, String telephone, NiveauSportif niveau})
        >(
          context: context,
          builder: (_) => _ProfileDialog(membre: membre),
        );
    if (saisie == null) return;
    await cubit.updateProfile(
      nom: saisie.nom,
      telephone: saisie.telephone,
      niveau: saisie.niveau,
      sports: membre.sportsPratiques,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final membre = auth.membre;
    if (membre == null) return const SizedBox.shrink();
    final historique = context.watch<EmpruntCubit>().state.historique;
    final recommandes = context
        .watch<MaterielCubit>()
        .state
        .items
        .where(
          (m) => m.empruntable && membre.sportsPratiques.contains(m.categorie),
        )
        .take(3);
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const TitleBlock(
            eyebrow: 'VOTRE COMPTE',
            title: 'Mon espace membre',
            subtitle: 'Profil, préférences sportives et historique.',
          ),
          const SizedBox(height: 18),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  membre.nom,
                  style: TextStyle(
                    color: context.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${membre.email}\n${membre.telephone}\n'
                  'Membre depuis le ${formatDate(membre.dateAdhesion)}\n'
                  'Niveau ${membre.niveauSportif.libelle.toLowerCase()} · compte ${membre.statut.valeur}',
                  style: TextStyle(color: context.muted, fontSize: 12),
                ),
                TextButton.icon(
                  onPressed: auth.busy
                      ? null
                      : () => _modifier(context, membre),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Modifier'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Mes sports', trailing: ''),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final sport in categoriesMateriel.where((c) => c != 'Autre'))
                FilterChip(
                  label: Text(sport),
                  selected: membre.sportsPratiques.contains(sport),
                  onSelected: auth.busy
                      ? null
                      : (ajoute) => context.read<AuthCubit>().updateProfile(
                          nom: membre.nom,
                          telephone: membre.telephone,
                          niveau: membre.niveauSportif,
                          sports: [
                            ...membre.sportsPratiques.where((s) => s != sport),
                            if (ajoute) sport,
                          ],
                        ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Recommandé pour vous', trailing: ''),
          const SizedBox(height: 10),
          if (recommandes.isEmpty)
            const SurfaceCard(
              child: Text('Aucun matériel disponible pour vos sports.'),
            ),
          for (final materiel in recommandes) ...[
            SurfaceCard(child: Text('${materiel.nom} · ${materiel.categorie}')),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 20),
          SectionHeading(
            title: 'Historique',
            trailing: '${historique.length} prêt(s)',
          ),
          const SizedBox(height: 10),
          if (historique.isEmpty)
            const SurfaceCard(child: Text('Aucun prêt terminé.')),
          for (final emprunt in historique) ...[
            EmpruntItem(key: ValueKey(emprunt.id), emprunt: emprunt),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog({required this.membre});
  final MembreSportif membre;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.membre.nom);
  late final _telephone = TextEditingController(text: widget.membre.telephone);
  late NiveauSportif _niveau = widget.membre.niveauSportif;

  @override
  void dispose() {
    _nom.dispose();
    _telephone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Modifier le profil'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nom,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: Validators.obligatoire,
            ),
            TextFormField(
              controller: _telephone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
              validator: Validators.telephone,
            ),
            DropdownButtonFormField<NiveauSportif>(
              initialValue: _niveau,
              decoration: const InputDecoration(labelText: 'Niveau'),
              items: [
                for (final n in NiveauSportif.values)
                  DropdownMenuItem(value: n, child: Text(n.libelle)),
              ],
              onChanged: (value) => _niveau = value!,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, (
            nom: _nom.text.trim(),
            telephone: _telephone.text.trim(),
            niveau: _niveau,
          ));
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
