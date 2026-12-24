import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/models/message.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/view_models/message_cubit.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final membre = context.read<AuthCubit>().state.membre;
    if (_controller.text.trim().isEmpty || _sending || membre == null) return;
    setState(() => _sending = true);
    try {
      await context.read<MessageCubit>().envoyer(membre, _controller.text);
      if (mounted) _controller.clear();
    } catch (error) {
      if (mounted) showNotice(context, AuthCubit.messageFor(error));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _supprimer(Message message) async {
    final cubit = context.read<MessageCubit>();
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce message ?'),
        content: Text(message.contenu, maxLines: 4),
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
    if (confirme != true) return;
    try {
      await cubit.supprimer(message.id);
    } catch (error) {
      if (mounted) showNotice(context, AuthCubit.messageFor(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final state = context.watch<MessageCubit>().state;
    final uid = auth.membre?.uid;
    return PageFrame(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TitleBlock(
              eyebrow: 'COMMUNAUTÉ',
              title: 'Messagerie du club',
              subtitle: 'Appui long sur un message pour le supprimer.',
            ),
            const SizedBox(height: 12),
            Expanded(
              child: state.error != null
                  ? Center(child: Text(AuthCubit.messageFor(state.error!)))
                  : state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : state.items.isEmpty
                  ? const Center(child: Text('Aucun message pour le moment.'))
                  : ListView.builder(
                      // Le plus récent reste visible en bas.
                      reverse: true,
                      itemCount: state.items.length,
                      itemBuilder: (context, index) {
                        final message = state.items[index];
                        final mine = message.uid == uid;
                        return _MessageBubble(
                          message: message,
                          mine: mine,
                          onDelete: mine || auth.isAdmin
                              ? () => _supprimer(message)
                              : null,
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _send(),
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Écrire un message…',
                      filled: true,
                      fillColor: context.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Envoyer',
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.onDelete,
  });

  final Message message;
  final bool mine;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: GestureDetector(
      onLongPress: onDelete,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: mine ? context.teinteVerte : context.surface,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mine ? 'Vous' : message.auteurNom,
              style: TextStyle(
                color: context.accent,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(message.contenu, style: TextStyle(color: context.ink)),
            const SizedBox(height: 4),
            Text(
              '${formatDate(message.dateEnvoi)} · ${TimeOfDay.fromDateTime(message.dateEnvoi).format(context)}',
              style: TextStyle(color: context.muted, fontSize: 10),
            ),
          ],
        ),
      ),
    ),
  );
}
