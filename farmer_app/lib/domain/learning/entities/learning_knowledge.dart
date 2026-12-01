class KnowledgeCollection {
  final String id;
  final String title;
  final String description;
  final List<String> itemIds;
  final String category;

  KnowledgeCollection({
    required this.id,
    required this.title,
    required this.description,
    required this.itemIds,
    required this.category,
  });
}

class ScriptureCollection {
  final String id;
  final String title;
  final List<String> shastraIds;
  final String sampradaya;

  ScriptureCollection({
    required this.id,
    required this.title,
    required this.shastraIds,
    required this.sampradaya,
  });
}

class ResearchArchive {
  final String id;
  final String topic;
  final List<String> publicationIds;
  final List<String> researcherIds;

  ResearchArchive({
    required this.id,
    required this.topic,
    required this.publicationIds,
    required this.researcherIds,
  });
}

class StudyMaterial {
  final String id;
  final String title;
  final String type; // PDF, Audio, Video, ManuscriptScan
  final String url;
  final List<String> tags;

  StudyMaterial({
    required this.id,
    required this.title,
    required this.type,
    required this.url,
    required this.tags,
  });
}
