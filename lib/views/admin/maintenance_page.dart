import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/services/firestore_service.dart';
import 'package:pretdematerielsportif/models/maintenance.dart';

class MaintenanceManagementPage extends StatefulWidget {
  const MaintenanceManagementPage({super.key});

  @override
  State<MaintenanceManagementPage> createState() =>
      _MaintenanceManagementPageState();
}

class _MaintenanceManagementPageState extends State<MaintenanceManagementPage> {
  Future<void> _addMaintenance() async {
    final draft = await showDialog<_MaintenanceDraft>(
      context: context,
      builder: (_) => const _MaintenanceFormDialog(),
    );
    if (draft == null) return;
    try {
      await FirestoreService.createMaintenance(
        materielNom: draft.materielNom,
        description: draft.description,
        cout: draft.cout,
      );
    } catch (error) {
      if (mounted) showNotice(context, 'Échec de l’enregistrement : $error');
    }
  }

  Future<void> _finishMaintenance(Maintenance maintenance) async {
    try {
      await FirestoreService.finishMaintenance(maintenance.id);
    } catch (error) {
      if (mounted) showNotice(context, 'Impossible de mettre à jour : $error');
    }
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Maintenance')),
    body: PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const TitleBlock(
            eyebrow: 'SUIVI DU MATÉRIEL',
            title: 'Maintenance',
            subtitle: 'Enregistre les réparations et suis leur avancement.',
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: _addMaintenance,
              icon: const Icon(Icons.add),
              label: const Text('Signaler une réparation'),
            ),
          ),
          const SizedBox(height: 18),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirestoreService.watchMaintenances(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return SurfaceCard(
                  child: Text(
                    'Impossible de charger les réparations. Vérifie les règles Firestore de la collection maintenance.\n${snapshot.error}',
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final records = snapshot.data!.docs
                  .map((doc) => Maintenance.fromMap(doc.id, doc.data()))
                  .toList();
              if (records.isEmpty) {
                return const SurfaceCard(
                  child: Text('Aucune réparation enregistrée.'),
                );
              }
              return Column(
                children: [
                  for (final maintenance in records) ...[
                    SurfaceCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.build_outlined, color: kGreen),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  maintenance.materielNom,
                                  style: const TextStyle(
                                    color: kInk,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(maintenance.description),
                                const SizedBox(height: 5),
                                Text(
                                  'Début : ${_date(maintenance.dateDebut)}${maintenance.dateFin == null ? '' : ' · Fin : ${_date(maintenance.dateFin!)}'}${maintenance.cout == null ? '' : ' · ${maintenance.cout!.toStringAsFixed(2)}'}',
                                  style: const TextStyle(
                                    color: kMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                maintenance.statut,
                                style: TextStyle(
                                  color: maintenance.dateFin == null
                                      ? const Color(0xFFB56A2A)
                                      : kGreen,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              if (maintenance.dateFin == null)
                                TextButton(
                                  onPressed: () =>
                                      _finishMaintenance(maintenance),
                                  child: const Text('Terminer'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _MaintenanceDraft {
  const _MaintenanceDraft(this.materielNom, this.description, this.cout);
  final String materielNom;
  final String description;
  final double? cout;
}

class _MaintenanceFormDialog extends StatefulWidget {
  const _MaintenanceFormDialog();

  @override
  State<_MaintenanceFormDialog> createState() => _MaintenanceFormDialogState();
}

class _MaintenanceFormDialogState extends State<_MaintenanceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _materiel = TextEditingController();
  final _description = TextEditingController();
  final _cout = TextEditingController();

  @override
  void dispose() {
    _materiel.dispose();
    _description.dispose();
    _cout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nouvelle réparation'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _materiel,
              decoration: const InputDecoration(labelText: 'Matériel'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Indique le matériel concerné.'
                  : null,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              minLines: 2,
              maxLines: 4,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Décris la réparation.'
                  : null,
            ),
            TextFormField(
              controller: _cout,
              decoration: const InputDecoration(labelText: 'Coût (facultatif)'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) =>
                  value != null &&
                      value.trim().isNotEmpty &&
                      double.tryParse(value.replaceAll(',', '.')) == null
                  ? 'Saisis un coût valide.'
                  : null,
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
          final rawCost = _cout.text.trim().replaceAll(',', '.');
          Navigator.pop(
            context,
            _MaintenanceDraft(
              _materiel.text.trim(),
              _description.text.trim(),
              rawCost.isEmpty ? null : double.parse(rawCost),
            ),
          );
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
