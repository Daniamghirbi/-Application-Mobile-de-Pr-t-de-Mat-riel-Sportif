import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/utils/validators.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/widgets/materiel_card.dart';

/// Gestion de l'inventaire par l'administrateur.
class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  Future<void> _editer(BuildContext context, [Materiel? materiel]) async {
    final saisie = await showDialog<Materiel>(
      context: context,
      builder: (_) => _MaterielFormDialog(materiel: materiel),
    );
    if (saisie == null || !context.mounted) return;
    final cubit = context.read<MaterielCubit>();
    await _executer(
      context,
      () => cubit.enregistrer(saisie),
      'Matériel enregistré.',
    );
  }

  Future<void> _supprimer(BuildContext context, Materiel materiel) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce matériel ?'),
        content: Text(materiel.nom),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme != true || !context.mounted) return;
    final cubit = context.read<MaterielCubit>();
    await _executer(
      context,
      () => cubit.supprimer(materiel.id),
      'Matériel supprimé.',
    );
  }

  Future<void> _executer(
    BuildContext context,
    Future<void> Function() action,
    String succes,
  ) async {
    var message = succes;
    try {
      await action();
    } catch (error) {
      message = AuthCubit.messageFor(error);
    }
    if (context.mounted) showNotice(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MaterielCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Inventaire')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editer(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: PageFrame(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: [
            if (state.error != null)
              SurfaceCard(child: Text(AuthCubit.messageFor(state.error!)))
            else if (state.loading)
              const Center(child: CircularProgressIndicator())
            else if (state.items.isEmpty)
              const SurfaceCard(
                child: Text('Inventaire vide. Ajoutez un premier matériel.'),
              ),
            for (final materiel in state.items) ...[
              MaterielCard(
                materiel: materiel,
                actions: Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => _editer(context, materiel),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Modifier'),
                    ),
                    TextButton.icon(
                      onPressed: () => _supprimer(context, materiel),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Supprimer'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _MaterielFormDialog extends StatefulWidget {
  const _MaterielFormDialog({this.materiel});
  final Materiel? materiel;

  @override
  State<_MaterielFormDialog> createState() => _MaterielFormDialogState();
}

class _MaterielFormDialogState extends State<_MaterielFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.materiel?.nom);
  late final _reference = TextEditingController(
    text: widget.materiel?.reference,
  );
  late final _description = TextEditingController(
    text: widget.materiel?.description,
  );
  late String _categorie =
      categoriesMateriel.contains(widget.materiel?.categorie)
      ? widget.materiel!.categorie
      : categoriesMateriel.first;
  late EtatMateriel _etat = widget.materiel?.etat ?? EtatMateriel.bon;
  late bool _disponible = widget.materiel?.disponible ?? true;

  @override
  void dispose() {
    _nom.dispose();
    _reference.dispose();
    _description.dispose();
    super.dispose();
  }

  void _valider() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Materiel(
        id: widget.materiel?.id ?? '',
        nom: _nom.text.trim(),
        categorie: _categorie,
        reference: _reference.text.trim(),
        description: _description.text.trim(),
        etat: _etat,
        disponible: _disponible,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.materiel == null ? 'Nouveau matériel' : 'Modifier le matériel',
    ),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nom,
              decoration: const InputDecoration(labelText: 'Nom'),
              validator: Validators.obligatoire,
            ),
            TextFormField(
              controller: _reference,
              decoration: const InputDecoration(labelText: 'Référence'),
              validator: Validators.obligatoire,
            ),
            DropdownButtonFormField<String>(
              initialValue: _categorie,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: [
                for (final c in categoriesMateriel)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (value) => _categorie = value!,
            ),
            DropdownButtonFormField<EtatMateriel>(
              initialValue: _etat,
              decoration: const InputDecoration(labelText: 'État'),
              items: [
                for (final e in EtatMateriel.values)
                  DropdownMenuItem(value: e, child: Text(e.libelle)),
              ],
              onChanged: (value) => _etat = value!,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 2,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Prêt autorisé'),
              value: _disponible,
              onChanged: (value) => setState(() => _disponible = value),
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
      FilledButton(onPressed: _valider, child: const Text('Enregistrer')),
    ],
  );
}
