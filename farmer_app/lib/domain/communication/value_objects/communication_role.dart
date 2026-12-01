class CommunicationRole {
  final String id;
  final String name;
  final List<String> permissions;
  final String contextType; // e.g., 'CHANNEL', 'VOICE_SPACE', 'CONVERSATION'

  CommunicationRole({
    required this.id,
    required this.name,
    required this.permissions,
    required this.contextType,
  });
}
