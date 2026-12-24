import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/services/firestore_service.dart';
import 'package:pretdematerielsportif/models/message.dart';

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
    final content = _controller.text.trim();
    if (content.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await FirestoreService.sendMessage(content);
      _controller.clear();
    } catch (error) {
      if (mounted) showNotice(context, 'Message non envoyé : $error');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TitleBlock(
            eyebrow: 'COMMUNAUTÉ',
            title: 'Messagerie du club',
            subtitle: 'Échangez avec les membres et suivez les annonces.',
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFFE6F3E8),
                        child: Icon(Icons.groups_rounded, color: kGreen),
                      ),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Groupe du club',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: kInk,
                            ),
                          ),
                          Text(
                            'Messages en direct',
                            style: TextStyle(fontSize: 11, color: kMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 25),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirestoreService.watchMessages(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Impossible de charger les messages. Vérifie les règles Firestore.\\n${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final messages = snapshot.data!.docs
                            .map((doc) => Message.fromMap(doc.id, doc.data()))
                            .toList();
                        if (messages.isEmpty) {
                          return const Center(
                            child: Text('Aucun message. Écris le premier !'),
                          );
                        }
                        final uid = FirebaseAuth.instance.currentUser?.uid;
                        return ListView.builder(
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            return _MessageBubble(
                              text: message.contenu,
                              author: message.auteurNom,
                              time: TimeOfDay.fromDateTime(
                                message.dateEnvoi,
                              ).format(context),
                              mine: message.uid == uid,
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: 'Écrire un message…',
                            filled: true,
                            fillColor: kCanvas,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _sending ? null : _send,
                        icon: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.text,
    required this.author,
    required this.time,
    required this.mine,
  });

  final String text;
  final String author;
  final String time;
  final bool mine;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      constraints: const BoxConstraints(maxWidth: 360),
      decoration: BoxDecoration(
        color: mine ? const Color(0xFFE4F1E7) : const Color(0xFFF1F3F1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mine ? 'Vous' : author,
            style: const TextStyle(
              color: kGreen,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(color: kInk, fontSize: 13)),
          const SizedBox(height: 4),
          Text(time, style: const TextStyle(color: kMuted, fontSize: 10)),
        ],
      ),
    ),
  );
}
