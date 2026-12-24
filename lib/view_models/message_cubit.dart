import 'package:pretdematerielsportif/models/membre_sportif.dart';
import 'package:pretdematerielsportif/models/message.dart';
import 'package:pretdematerielsportif/services/message_service.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/view_models/liste_cubit.dart';

class MessageCubit extends ListeCubit<Message> {
  MessageCubit(this._service) : super(_service.watch());

  static const longueurMax = 2000;
  final MessageService _service;

  Future<void> envoyer(MembreSportif auteur, String texte) async {
    final contenu = texte.trim();
    if (contenu.isEmpty) return;
    if (contenu.length > longueurMax) {
      throw const MetierException('Message trop long ($longueurMax maximum).');
    }
    await _service.envoyer(auteur, contenu);
  }

  Future<void> supprimer(String id) => _service.supprimer(id);
}
