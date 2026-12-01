enum VoiceRole {
  host,
  speaker,
  listener,
}

class VoiceTopic {
  final String title;
  final List<String> tags;

  VoiceTopic({
    required this.title,
    this.tags = const [],
  });
}

enum LivestreamStatus {
  scheduled,
  live,
  ended,
  cancelled,
}
