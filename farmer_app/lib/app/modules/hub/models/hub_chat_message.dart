import 'package:get/get.dart';
import 'hub_participant.dart';

class HubChatMessage {
  final String senderId;
  final String senderName;
  final String body;
  final DateTime timestamp;

  HubChatMessage({
    required this.senderId,
    required this.senderName,
    required this.body,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory HubChatMessage.fromPayload(
    Map<String, dynamic> payload,
    Map<String, HubParticipant> presence,
  ) {
    final sessionId = payload['session_id'] as String? ?? '';
    final from = payload['from'] as String? ?? '';
    final rawBody = payload['body'];

    final body = _extractText(rawBody);

    final senderName = from.isNotEmpty
        ? from
        : (presence[sessionId]?.displayName ?? 'Anonymous');

    return HubChatMessage(
      senderId: sessionId,
      senderName: senderName,
      body: body,
    );
  }

  static String _extractText(dynamic rawBody) {
    if (rawBody == null) return '';
    if (rawBody is String) return rawBody;
    if (rawBody is Map<String, dynamic>) {
      return rawBody['text'] as String? ?? rawBody['id'] as String? ?? '';
    }
    return rawBody.toString();
  }
}

class HubChatMessageGroup {
  final String senderId;
  final String senderName;
  final RxList<HubChatMessage> messages;
  bool isExpanded;

  HubChatMessageGroup({
    required this.senderId,
    required this.senderName,
    List<HubChatMessage>? messages,
    this.isExpanded = true,
  }) : messages = RxList<HubChatMessage>(messages ?? []);
}
