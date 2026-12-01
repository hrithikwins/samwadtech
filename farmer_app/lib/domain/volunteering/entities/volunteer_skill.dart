class VolunteerSkill {
  final String id;
  final String name;
  final String categoryId;

  VolunteerSkill({
    required this.id,
    required this.name,
    required this.categoryId,
  });
}

class SkillCategory {
  final String id;
  final String name;

  SkillCategory({
    required this.id,
    required this.name,
  });
}

class SkillVerification {
  final String skillId;
  final String volunteerId;
  final String verifiedBy;
  final DateTime verifiedAt;
  final String evidenceUrl;

  SkillVerification({
    required this.skillId,
    required this.volunteerId,
    required this.verifiedBy,
    required this.verifiedAt,
    required this.evidenceUrl,
  });
}

class SkillLevel {
  final String skillId;
  final String volunteerId;
  final int level; // 1 to 5
  final DateTime updatedAt;

  SkillLevel({
    required this.skillId,
    required this.volunteerId,
    required this.level,
    required this.updatedAt,
  });
}
