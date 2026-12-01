class HubParticipant {
  final String sessionId;
  final String displayName;
  final bool isLocal;

  HubParticipant({
    required this.sessionId,
    required this.displayName,
    this.isLocal = false,
  });

  factory HubParticipant.fromPresence(String sessionId, Map<String, dynamic> meta) {
    final profile = meta['profile'] as Map<String, dynamic>? ?? {};
    return HubParticipant(
      sessionId: sessionId,
      displayName: profile['displayName'] as String? ?? 'Anonymous',
    );
  }
}
