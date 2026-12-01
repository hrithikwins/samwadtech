import 'package:flutter/material.dart';
import 'package:dharma_kendra/domain/learning/entities/learning_core.dart';
import 'package:dharma_kendra/domain/learning/entities/learning_framework.dart';
import 'package:dharma_kendra/domain/learning/entities/learning_extensions.dart';

// ── Existing aggregated view models ──

class LearningHubData {
  final StudentIdentity identity;
  final LearningJourney journey;
  final List<Enrollment> activeEnrollments;
  final List<Course> recommendedCourses;
  final List<GurukulProgram> gurukulPrograms;
  final List<TeacherProfile> featuredTeachers;
  final List<Certificate> userCertificates;
  final List<StudyCircleInfo> studyCircles;

  LearningHubData({
    required this.identity,
    required this.journey,
    required this.activeEnrollments,
    required this.recommendedCourses,
    required this.gurukulPrograms,
    required this.featuredTeachers,
    required this.userCertificates,
    required this.studyCircles,
  });
}

class StudentIdentity {
  final String userId;
  final String currentLevel;
  final int totalLessonsCompleted;
  final int programsCompleted;
  final int streakDays;
  final int totalXp;
  final List<String> currentInterests;

  StudentIdentity({
    required this.userId,
    required this.currentLevel,
    required this.totalLessonsCompleted,
    required this.programsCompleted,
    required this.streakDays,
    this.totalXp = 0,
    required this.currentInterests,
  });

  double get xpProgress => (totalXp % 1000) / 1000;
  String get nextLevel {
    const levels = ['Seeker', 'Student', 'Scholar', 'Acharya'];
    final idx = levels.indexOf(currentLevel);
    if (idx < 0 || idx >= levels.length - 1) return 'Master';
    return levels[idx + 1];
  }
}

class LearningJourney {
  final String? firstCourseId;
  final String? firstTeacherId;
  final String? firstCertificateId;
  final List<LearningMilestoneInfo> milestones;
  final List<LearningActivity> activities;

  LearningJourney({
    this.firstCourseId,
    this.firstTeacherId,
    this.firstCertificateId,
    required this.milestones,
    required this.activities,
  });
}

class LearningMilestoneInfo {
  final String id;
  final String title;
  final DateTime earnedAt;
  final String icon;

  LearningMilestoneInfo({
    required this.id,
    required this.title,
    required this.earnedAt,
    required this.icon,
  });
}

class LearningActivity {
  final String type;
  final String title;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  LearningActivity({
    required this.type,
    required this.title,
    required this.timestamp,
    required this.metadata,
  });
}

class TeacherRelationship {
  final String teacherId;
  final String teacherName;
  final String role;
  final DateTime startedAt;

  TeacherRelationship({
    required this.teacherId,
    required this.teacherName,
    required this.role,
    required this.startedAt,
  });
}

class StudyCircleInfo {
  final String id;
  final String courseId;
  final String communityId;
  final String name;
  final String userRole;
  final int participationScore;

  StudyCircleInfo({
    required this.id,
    required this.courseId,
    required this.communityId,
    required this.name,
    required this.userRole,
    required this.participationScore,
  });
}

class LearningIdentitySummary {
  final StudentIdentity identity;
  final List<Certificate> certificates;
  final List<TeacherRelationship> teachers;
  final List<LearningMilestoneInfo> milestones;

  LearningIdentitySummary({
    required this.identity,
    required this.certificates,
    required this.teachers,
    required this.milestones,
  });
}

class OrganizationLearningSummary {
  final String organizationId;
  final List<Course> courses;
  final List<GurukulProgram> programs;
  final List<String> teacherIds;
  final int activeStudentsCount;

  OrganizationLearningSummary({
    required this.organizationId,
    required this.courses,
    required this.programs,
    required this.teacherIds,
    required this.activeStudentsCount,
  });
}

class CourseDetail {
  final Course course;
  final List<Module> modules;
  final List<Lesson> lessons;
  final TeacherProfile teacher;
  final String teacherName;
  final int studentCount;
  final bool isEnrolled;
  final double progress;

  CourseDetail({
    required this.course,
    required this.modules,
    required this.lessons,
    required this.teacher,
    required this.teacherName,
    required this.studentCount,
    this.isEnrolled = false,
    this.progress = 0.0,
  });
}

// ── NEW: Schema-backed models ──

class Scripture {
  final String id;
  final String title;
  final String? titleSanskrit;
  final String category;
  final String? parentScriptureId;
  final List<String> tradition;
  final int? totalChapters;
  final int? totalVerses;
  final String language;
  final String? description;
  final Map<String, dynamic>? metadata;
  final DateTime? createdAt;

  Scripture({
    required this.id,
    required this.title,
    this.titleSanskrit,
    required this.category,
    this.parentScriptureId,
    this.tradition = const [],
    this.totalChapters,
    this.totalVerses,
    required this.language,
    this.description,
    this.metadata,
    this.createdAt,
  });

  String get categoryLabel {
    const labels = {
      'veda': 'Veda',
      'upanishad': 'Upanishad',
      'purana': 'Purana',
      'smriti': 'Smriti',
      'itihasa': 'Itihasa',
      'agama': 'Agama',
      'darshana_sutra': 'Darshana Sutra',
      'stotra_sangraha': 'Stotra',
    };
    return labels[category] ?? category;
  }

  IconData get categoryIcon {
    final icons = <String, IconData>{
      'veda': Icons.auto_awesome,
      'upanishad': Icons.self_improvement,
      'purana': Icons.menu_book,
      'smriti': Icons.article_outlined,
      'itihasa': Icons.auto_stories,
      'agama': Icons.explore_outlined,
      'darshana_sutra': Icons.psychology_outlined,
      'stotra_sangraha': Icons.music_note_outlined,
    };
    return icons[category] ?? Icons.library_books_outlined;
  }
}

class ScriptureChapter {
  final String id;
  final String scriptureId;
  final int number;
  final String? title;
  final String? titleSanskrit;
  final String? description;
  final int? verseCount;
  final Map<String, dynamic>? metadata;
  final DateTime? createdAt;

  ScriptureChapter({
    required this.id,
    required this.scriptureId,
    required this.number,
    this.title,
    this.titleSanskrit,
    this.description,
    this.verseCount,
    this.metadata,
    this.createdAt,
  });

  String get displayTitle => title ?? 'Chapter $number';
}

class Verse {
  final String id;
  final String? chapterId;
  final String verseNumber;
  final String scriptureId;
  final String? textSanskrit;
  final String? textIast;
  final String? textTransliteration;
  final List<WordBreakdown>? wordByWord;
  final String? translationHindi;
  final String? translationEnglish;
  final String? translationTelugu;
  final String? translationTamil;
  final String? translationKannada;
  final String? translationOdia;
  final String? notes;
  final String? audioUrl;
  final int? audioDurationSec;
  final Map<String, dynamic>? metadata;
  final int? sortOrder;
  final String? verseType;
  final String? parentVerseId;
  final DateTime? createdAt;

  Verse({
    required this.id,
    this.chapterId,
    required this.verseNumber,
    required this.scriptureId,
    this.textSanskrit,
    this.textIast,
    this.textTransliteration,
    this.wordByWord,
    this.translationHindi,
    this.translationEnglish,
    this.translationTelugu,
    this.translationTamil,
    this.translationKannada,
    this.translationOdia,
    this.notes,
    this.audioUrl,
    this.audioDurationSec,
    this.metadata,
    this.sortOrder,
    this.verseType,
    this.parentVerseId,
    this.createdAt,
  });
}

class WordBreakdown {
  final String word;
  final String iast;
  final String meaningHindi;
  final String? meaningEnglish;
  final String? grammar;

  WordBreakdown({
    required this.word,
    required this.iast,
    required this.meaningHindi,
    this.meaningEnglish,
    this.grammar,
  });

  factory WordBreakdown.fromJson(Map<String, dynamic> json) {
    return WordBreakdown(
      word: json['word'] as String? ?? '',
      iast: json['iast'] as String? ?? '',
      meaningHindi: json['meaning_hindi'] as String? ?? '',
      meaningEnglish: json['meaning_english'] as String?,
      grammar: json['grammar'] as String?,
    );
  }
}

class PhilosophicalSchool {
  final String id;
  final String? nameSanskrit;
  final String nameEnglish;
  final String category;
  final String? founder;
  final String? description;
  final List<SchoolTenet> keyTenets;
  final String? parentSchoolId;

  PhilosophicalSchool({
    required this.id,
    this.nameSanskrit,
    required this.nameEnglish,
    required this.category,
    this.founder,
    this.description,
    this.keyTenets = const [],
    this.parentSchoolId,
  });

  String get categoryLabel {
    const labels = {'darshana': 'Darshana', 'sampradaya': 'Sampradaya', 'upasana_marga': 'Upasana Marga'};
    return labels[category] ?? category;
  }
}

class SchoolTenet {
  final String? sanskrit;
  final String english;

  SchoolTenet({this.sanskrit, required this.english});

  factory SchoolTenet.fromJson(Map<String, dynamic> json) {
    return SchoolTenet(
      sanskrit: json['sanskrit'] as String?,
      english: json['english'] as String? ?? '',
    );
  }
}

class SanskritCourse {
  final String id;
  final String title;
  final String? description;
  final int? difficulty;
  final String? category;
  final String? thumbnailUrl;
  final int lessonCount;
  final double progress;

  SanskritCourse({
    required this.id,
    required this.title,
    this.description,
    this.difficulty,
    this.category,
    this.thumbnailUrl,
    this.lessonCount = 0,
    this.progress = 0.0,
  });

  String get difficultyLabel {
    if (difficulty == null) return 'Beginner';
    const labels = ['Beginner', 'Intermediate', 'Advanced', 'Mastery'];
    return labels.elementAt((difficulty! - 1).clamp(0, labels.length - 1));
  }
}

class SanskritLesson {
  final String id;
  final String? courseId;
  final String? title;
  final String? titleSanskrit;
  final String lessonType;
  final int order;
  final String? theoryContent;
  final int xpReward;
  final List<String> newWordIds;
  final List<String> grammarRules;
  final int exerciseCount;

  SanskritLesson({
    required this.id,
    this.courseId,
    this.title,
    this.titleSanskrit,
    required this.lessonType,
    required this.order,
    this.theoryContent,
    this.xpReward = 10,
    this.newWordIds = const [],
    this.grammarRules = const [],
    this.exerciseCount = 0,
  });
}

class SanskritExercise {
  final String id;
  final String lessonId;
  final String exerciseType;
  final String? prompt;
  final String? promptSanskrit;
  final String? correctAnswer;
  final List<String>? options;
  final String? explanation;
  final String? hint;
  final int? difficulty;
  final int? xpReward;

  SanskritExercise({
    required this.id,
    required this.lessonId,
    required this.exerciseType,
    this.prompt,
    this.promptSanskrit,
    this.correctAnswer,
    this.options,
    this.explanation,
    this.hint,
    this.difficulty,
    this.xpReward,
  });

  bool get isMultipleChoice => exerciseType == 'multiple_choice' || options != null && options!.length > 2;
  bool get isFillBlank => exerciseType == 'fill_blank_sandhi' || exerciseType == 'fill_blank_declension';
  bool get isMatchWords => exerciseType == 'match_word_meaning';
  bool get isReorder => exerciseType == 'rearrange_shloka';
  bool get isTranslate => exerciseType == 'translate_sans_to_eng' || exerciseType == 'translate_eng_to_sans';
}

class Stotram {
  final String id;
  final String title;
  final String? titleSanskrit;
  final String? deity;
  final String? tradition;
  final int totalVerses;
  final String? description;
  final String? fullAudioUrl;
  final int? fullAudioDurationSec;
  final Map<String, dynamic>? metadata;

  Stotram({
    required this.id,
    required this.title,
    this.titleSanskrit,
    this.deity,
    this.tradition,
    this.totalVerses = 0,
    this.description,
    this.fullAudioUrl,
    this.fullAudioDurationSec,
    this.metadata,
  });
}

class StotramVerse {
  final String id;
  final String stotramId;
  final int verseNumber;
  final String? textSanskrit;
  final String? textIast;
  final List<WordBreakdown>? wordByWord;
  final String? translationHindi;
  final String? meaningPhrase;
  final String? audioUrl;
  final int? audioStartSec;

  StotramVerse({
    required this.id,
    required this.stotramId,
    required this.verseNumber,
    this.textSanskrit,
    this.textIast,
    this.wordByWord,
    this.translationHindi,
    this.meaningPhrase,
    this.audioUrl,
    this.audioStartSec,
  });
}

class Quiz {
  final String id;
  final String title;
  final String? description;
  final String quizType;
  final int? questionCount;
  final int? difficulty;
  final int? timeLimitSec;
  final int? passingScorePct;
  final int? bestScore;
  final int? attemptsCount;

  Quiz({
    required this.id,
    required this.title,
    this.description,
    required this.quizType,
    this.questionCount,
    this.difficulty,
    this.timeLimitSec,
    this.passingScorePct,
    this.bestScore,
    this.attemptsCount,
  });

  String get difficultyLabel {
    if (difficulty == null) return 'Mixed';
    const labels = ['Easy', 'Medium', 'Hard', 'Master'];
    return labels.elementAt((difficulty! - 1).clamp(0, labels.length - 1));
  }
}

class QuizQuestion {
  final String id;
  final String quizId;
  final String questionType;
  final String prompt;
  final String? promptSanskrit;
  final String correctAnswer;
  final List<String>? options;
  final String? explanation;
  final int? points;
  final int? order;

  QuizQuestion({
    required this.id,
    required this.quizId,
    required this.questionType,
    required this.prompt,
    this.promptSanskrit,
    required this.correctAnswer,
    this.options,
    this.explanation,
    this.points,
    this.order,
  });

  bool get isMultipleChoice => options != null && options!.length >= 2;
  bool get isFillBlank => questionType == 'fill_blank' || questionType == 'sandhi_split' || questionType == 'case_identification';
  bool get isShortAnswer => questionType == 'short_answer';
  bool get isMatching => questionType == 'matching' || questionType == 'match_pairs';
  bool get isReorder => questionType == 'reorder_shloka' || questionType == 'reorder';
  bool get isCompleteShloka => questionType == 'complete_shloka_second_half' || questionType == 'complete_shloka';
}

class QuizAttempt {
  final String id;
  final String quizId;
  final int score;
  final int totalPossible;
  final double percentage;
  final int timeTakenSec;
  final DateTime? completedAt;
  final List<AnswerRecord>? answers;

  QuizAttempt({
    required this.id,
    required this.quizId,
    required this.score,
    required this.totalPossible,
    required this.percentage,
    required this.timeTakenSec,
    this.completedAt,
    this.answers,
  });

  bool get passed => percentage >= 60;
}

class AnswerRecord {
  final String questionId;
  final String submitted;
  final bool correct;

  AnswerRecord({
    required this.questionId,
    required this.submitted,
    required this.correct,
  });

  factory AnswerRecord.fromJson(Map<String, dynamic> json) {
    return AnswerRecord(
      questionId: json['question_id'] as String? ?? '',
      submitted: json['submitted'] as String? ?? '',
      correct: json['correct'] as bool? ?? false,
    );
  }
}

class FlashcardDeck {
  final String id;
  final String title;
  final String? description;
  final String? sourceType;
  final int cardCount;
  final int dueCount;

  FlashcardDeck({
    required this.id,
    required this.title,
    this.description,
    this.sourceType,
    this.cardCount = 0,
    this.dueCount = 0,
  });
}

class Flashcard {
  final String id;
  final String deckId;
  final String front;
  final String? frontIast;
  final String back;
  final String? backDetail;
  final String? audioFront;
  final String? associatedVerseId;
  final List<String>? tags;

  Flashcard({
    required this.id,
    required this.deckId,
    required this.front,
    this.frontIast,
    required this.back,
    this.backDetail,
    this.audioFront,
    this.associatedVerseId,
    this.tags,
  });
}

class FlashcardReview {
  final double easeFactor;
  final int intervalDays;
  final int repetitions;
  final DateTime? nextReviewAt;
  final int? lastRating;
  final int totalReviews;

  FlashcardReview({
    this.easeFactor = 2.5,
    this.intervalDays = 0,
    this.repetitions = 0,
    this.nextReviewAt,
    this.lastRating,
    this.totalReviews = 0,
  });
}

class VideoTutorial {
  final String id;
  final String title;
  final String? titleSanskrit;
  final String? description;
  final String? instructorName;
  final String provider;
  final String videoUrl;
  final String? thumbnailUrl;
  final int? durationSec;
  final String? language;
  final String? captionsUrl;
  final String? transcript;
  final List<String>? tags;
  final int? difficulty;
  final int progress;
  final bool completed;

  VideoTutorial({
    required this.id,
    required this.title,
    this.titleSanskrit,
    this.description,
    this.instructorName,
    required this.provider,
    required this.videoUrl,
    this.thumbnailUrl,
    this.durationSec,
    this.language,
    this.captionsUrl,
    this.transcript,
    this.tags,
    this.difficulty,
    this.progress = 0,
    this.completed = false,
  });

  String get durationFormatted {
    if (durationSec == null) return '';
    final min = durationSec! ~/ 60;
    final sec = durationSec! % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  double get progressFraction => progress > 0 && durationSec != null ? progress / durationSec! : 0;
}

class GlossaryWord {
  final String id;
  final String wordSanskrit;
  final String wordIast;
  final String? wordPhonetic;
  final String? partOfSpeech;
  final String? gender;
  final String? root;
  final String? meaningPrimary;
  final String? meaningHindi;
  final List<String>? meaningSecondary;
  final List<UsageExample>? usageExamples;
  final String? audioUrl;
  final int? difficultyLevel;
  final List<String>? tags;

  GlossaryWord({
    required this.id,
    required this.wordSanskrit,
    required this.wordIast,
    this.wordPhonetic,
    this.partOfSpeech,
    this.gender,
    this.root,
    this.meaningPrimary,
    this.meaningHindi,
    this.meaningSecondary,
    this.usageExamples,
    this.audioUrl,
    this.difficultyLevel,
    this.tags,
  });

  String get posLabel {
    const labels = {
      'noun': 'Noun', 'verb': 'Verb', 'indeclinable': 'Indecl.',
      'pronoun': 'Pronoun', 'adjective': 'Adj.', 'prefix': 'Prefix', 'suffix': 'Suffix',
    };
    return labels[partOfSpeech] ?? partOfSpeech ?? '';
  }
}

class UsageExample {
  final String sanskrit;
  final String iast;
  final String translation;

  UsageExample({
    required this.sanskrit,
    required this.iast,
    required this.translation,
  });

  factory UsageExample.fromJson(Map<String, dynamic> json) {
    return UsageExample(
      sanskrit: json['sanskrit'] as String? ?? '',
      iast: json['iast'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
    );
  }
}
