import 'package:meta/meta.dart';

@immutable
class KnowledgeVersion {
  final String id;
  final String entityId;
  final int versionNumber;
  final DateTime createdAt;
  final String createdBy;
  final Map<String, dynamic> dataSnapshot;

  const KnowledgeVersion({
    required this.id,
    required this.entityId,
    required this.versionNumber,
    required this.createdAt,
    required this.createdBy,
    required this.dataSnapshot,
  });
}

@immutable
class KnowledgeRevision {
  final String id;
  final String entityId;
  final String parentVersionId;
  final Map<String, dynamic> delta;
  final String authorId;
  final DateTime timestamp;
  final String reason;

  const KnowledgeRevision({
    required this.id,
    required this.entityId,
    required this.parentVersionId,
    required this.delta,
    required this.authorId,
    required this.timestamp,
    required this.reason,
  });
}

@immutable
class KnowledgeHistory {
  final String entityId;
  final List<KnowledgeVersion> versions;
  final List<KnowledgeRevision> revisions;

  const KnowledgeHistory({
    required this.entityId,
    this.versions = const [],
    this.revisions = const [],
  });
}
