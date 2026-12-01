class LearningProgram {
  final String id;
  final String title;
  final String description;
  final String organizationId;
  final List<String> courseIds;
  final List<String> learningPathIds;
  final String? parampara;
  final DateTime createdAt;

  LearningProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.organizationId,
    required this.courseIds,
    required this.learningPathIds,
    this.parampara,
    required this.createdAt,
  });
}

class Course {
  final String id;
  final String programId;
  final String title;
  final String description;
  final String curriculumId;
  final List<String> teacherIds;
  final String type; // Course, Workshop, Retreat, etc.
  final DateTime? startDate;
  final DateTime? endDate;

  Course({
    required this.id,
    required this.programId,
    required this.title,
    required this.description,
    required this.curriculumId,
    required this.teacherIds,
    required this.type,
    this.startDate,
    this.endDate,
  });
}

class Module {
  final String id;
  final String curriculumId;
  final String title;
  final String description;
  final int order;
  final List<String> lessonIds;

  Module({
    required this.id,
    required this.curriculumId,
    required this.title,
    required this.description,
    required this.order,
    required this.lessonIds,
  });
}

class Lesson {
  final String id;
  final String moduleId;
  final String title;
  final String description;
  final int order;
  final String contentType; // Video, Text, Audio, Quiz, LiveSession
  final String? contentUrl;

  Lesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.description,
    required this.order,
    required this.contentType,
    this.contentUrl,
  });
}

class Curriculum {
  final String id;
  final String title;
  final List<String> moduleIds;
  final String level; // Beginner, Intermediate, Advanced, Mastery
  final int version;

  Curriculum({
    required this.id,
    required this.title,
    required this.moduleIds,
    required this.level,
    required this.version,
  });
}

class LearningPath {
  final String id;
  final String title;
  final String description;
  final List<String> courseIds;
  final List<String> milestoneIds;

  LearningPath({
    required this.id,
    required this.title,
    required this.description,
    required this.courseIds,
    required this.milestoneIds,
  });
}

class LearningMilestone {
  final String id;
  final String title;
  final String description;
  final String? requirementType; // LessonCompleted, ModuleCompleted, CourseCompleted
  final String? requirementId;

  LearningMilestone({
    required this.id,
    required this.title,
    required this.description,
    this.requirementType,
    this.requirementId,
  });
}
