import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/widgets/calendrier_mois.dart';
import 'package:pretdematerielsportif/view_models/evenement_cubit.dart';
import 'package:pretdematerielsportif/view_models/liste_cubit.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/models/evenement_sportif.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  /// Jour choisi dans le calendrier ; `null` : tous les événements.
  DateTime? _jour;

  Future<void> _addEvent() async {
    final cubit = context.read<EvenementCubit>();
    final draft = await showDialog<_EventDraft>(
      context: context,
      builder: (_) => const _EventFormDialog(),
    );
    if (draft == null) return;
    try {
      await cubit.creer(
        EvenementSportif(
          id: '',
          titre: draft.titre,
          discipline: draft.discipline,
          lieu: draft.lieu,
          date: draft.date,
        ),
      );
    } catch (error) {
      if (mounted) showNotice(context, AuthCubit.messageFor(error));
    }
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    child: ListView(
      padding: const EdgeInsets.all(28),
      children: [
        const TitleBlock(
          eyebrow: 'LA VIE DU CLUB',
          title: 'Événements sportifs',
          subtitle: 'Découvrez les prochaines activités et inscrivez-vous.',
        ),
        const SizedBox(height: 18),
        if (context.watch<AuthCubit>().state.isAdmin)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: _addEvent,
              icon: const Icon(Icons.add),
              label: const Text('Créer un événement'),
            ),
          ),
        const SizedBox(height: 12),
        BlocBuilder<EvenementCubit, ListeState<EvenementSportif>>(
          builder: (context, state) {
            if (state.error != null) {
              return SurfaceCard(
                child: Text(AuthCubit.messageFor(state.error!)),
              );
            }
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            final jour = _jour;
            final events = [
              for (final event in state.items)
                if (jour == null || jourId(event.date) == jourId(jour)) event,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CalendrierMois(
                  marques: {for (final e in state.items) jourId(e.date)},
                  selection: jour,
                  onSelection: (choix) => setState(() => _jour = choix),
                ),
                const SizedBox(height: 18),
                SectionHeading(
                  title: jour == null
                      ? 'Tous les événements'
                      : 'Le ${formatDate(jour)}',
                  trailing: '${events.length}',
                ),
                const SizedBox(height: 10),
                if (events.isEmpty)
                  SurfaceCard(
                    child: Text(
                      jour == null
                          ? 'Aucun événement planifié pour le moment.'
                          : 'Aucun événement ce jour-là.',
                    ),
                  ),
                for (final event in events) ...[
                  _EventCard(key: ValueKey(event.id), event: event),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _EventDraft {
  const _EventDraft(this.titre, this.discipline, this.lieu, this.date);
  final String titre;
  final String discipline;
  final String lieu;
  final DateTime date;
}

class _EventFormDialog extends StatefulWidget {
  const _EventFormDialog();

  @override
  State<_EventFormDialog> createState() => _EventFormDialogState();
}

class _EventFormDialogState extends State<_EventFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titre = TextEditingController();
  final _discipline = TextEditingController();
  final _lieu = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    _titre.dispose();
    _discipline.dispose();
    _lieu.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Champ obligatoire.' : null;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Créer un événement'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titre,
              decoration: const InputDecoration(labelText: 'Titre'),
              validator: _required,
            ),
            TextFormField(
              controller: _discipline,
              decoration: const InputDecoration(
                labelText: 'Sport / discipline',
              ),
              validator: _required,
            ),
            TextFormField(
              controller: _lieu,
              decoration: const InputDecoration(labelText: 'Lieu'),
              validator: _required,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () async {
                      final value = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (value != null) setState(() => _date = value);
                    },
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text('${_date.day}/${_date.month}/${_date.year}'),
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final value = await showTimePicker(
                      context: context,
                      initialTime: _time,
                    );
                    if (value != null) setState(() => _time = value);
                  },
                  icon: const Icon(Icons.schedule),
                  label: Text(_time.format(context)),
                ),
              ],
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
          Navigator.pop(
            context,
            _EventDraft(
              _titre.text.trim(),
              _discipline.text.trim(),
              _lieu.text.trim(),
              DateTime(
                _date.year,
                _date.month,
                _date.day,
                _time.hour,
                _time.minute,
              ),
            ),
          );
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}

class _EventCard extends StatefulWidget {
  const _EventCard({super.key, required this.event});
  final EvenementSportif event;

  @override
  State<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<_EventCard> {
  /// Les inscrits ne sont pas visibles sans compte.
  late final _participants = context.read<AuthCubit>().state.membre == null
      ? null
      : context.read<EvenementCubit>().participants(widget.event.id);

  EvenementSportif get event => widget.event;

  IconData get _icon {
    final sport = event.discipline.toLowerCase();
    if (sport.contains('tennis')) return Icons.sports_tennis_rounded;
    if (sport.contains('course') || sport.contains('run')) {
      return Icons.directions_run_rounded;
    }
    return Icons.sports_soccer_rounded;
  }

  Color get _tint => event.discipline.toLowerCase().contains('tennis')
      ? context.teinteOrange
      : context.teinteVerte;

  @override
  Widget build(BuildContext context) => StreamBuilder<Set<String>>(
    stream: _participants,
    builder: (context, snapshot) {
      final membre = context.watch<AuthCubit>().state.membre;
      final participants = snapshot.data ?? const <String>{};
      final registered = participants.contains(membre?.uid);
      final eventDate = event.date;
      return SurfaceCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: _tint,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                children: [
                  Text(
                    '${eventDate.day}',
                    style: TextStyle(
                      fontSize: 21,
                      color: context.accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${eventDate.month.toString().padLeft(2, '0')}/${eventDate.year}',
                    style: TextStyle(
                      color: context.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.titre,
                    style: TextStyle(
                      color: context.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.discipline} · ${event.lieu} · ${TimeOfDay.fromDateTime(eventDate).format(context)}',
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(_icon, size: 15, color: context.accent),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          membre == null
                              ? 'Connectez-vous pour participer'
                              : '${participants.length} participant(s)',
                          style: TextStyle(color: context.muted, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (membre != null)
                    OutlinedButton(
                      onPressed: !snapshot.hasData
                          ? null
                          : () async {
                              try {
                                await context
                                    .read<EvenementCubit>()
                                    .basculerInscription(
                                      event.id,
                                      membre,
                                      inscrit: registered,
                                    );
                              } catch (error) {
                                if (context.mounted) {
                                  showNotice(
                                    context,
                                    AuthCubit.messageFor(error),
                                  );
                                }
                              }
                            },
                      child: Text(registered ? 'Annuler' : 'Participer'),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
