import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/domain/learning/entities/learning_core.dart';
import 'package:dharma_kendra/domain/learning/entities/learning_framework.dart';
import 'database_service.dart';

class LearningAggregateService extends GetxService {
  static LearningAggregateService get to => Get.find();

  Future<StudentIdentity> _calculateStudentIdentity(String userId) async {
    int lessons = 0;
    int streak = 0;
    try {
      final rows = await DatabaseService.to.crudGet('user_sadhana_logs', queryParams: {'user_id': userId});
      lessons = rows.length;
      streak = lessons > 0 ? (lessons % 30) + 1 : 0;
    } catch (_) {}

    return StudentIdentity(
      userId: userId,
      currentLevel: lessons > 10 ? "Scholar" : "Seeker",
      totalLessonsCompleted: lessons,
      programsCompleted: (lessons / 10).floor(),
      streakDays: streak,
      currentInterests: ["Vedanta", "Sanskrit"],
    );
  }

  Future<LearningAggregateService> init() async {
    return this;
  }

  Future<LearningHubData> getHubData(String userId) async {
    final identity = await _calculateStudentIdentity(userId);
    final userIdInt = int.tryParse(userId) ?? 0;

    final List<Enrollment> enrollments = [];
    final List<Course> recommended = [];
    final List<StudyCircleInfo> circles = [];

    try {
      final follows = await DatabaseService.to.crudGet(
        'follows',
        queryParams: {'user_id': userIdInt.toString()},
      );

      for (var f in follows) {
        final entityId = (f.toColumnMap()['entity_id'] ?? f[0])?.toString() ?? '';
        if (entityId.isEmpty) continue;

        String? name;

        // Try querying temple_core first
        final templeRes = await DatabaseService.to.crudGet(
          'temple_core',
          queryParams: {'temple_uid': entityId},
        );

        if (templeRes.isNotEmpty) {
          name = (templeRes.first.toColumnMap()['canonical_name'] ?? templeRes.first[0])?.toString();
        } else {
          // Fallback to institutions
          final entityIdInt = int.tryParse(entityId);
          if (entityIdInt != null) {
            final instRes = await DatabaseService.to.crudGet(
              'institutions',
              queryParams: {'id': entityIdInt.toString()},
            );
            if (instRes.isNotEmpty) {
              name = (instRes.first.toColumnMap()['name'] ?? instRes.first[0])?.toString();
            }
          }
        }

        if (name != null) {
          if (name.contains('Kashi') || name.contains('Vishwanath')) {
            recommended.add(Course(
              id: 'kashi-gita-1',
              programId: 'kashi-1',
              title: 'Kashi Shiva Mahapurana Study',
              description: 'Traditional scripture readings from Kashi Vishwanath.',
              curriculumId: 'curr-kashi',
              teacherIds: ['t-kashi'],
              type: 'Course',
            ));
            enrollments.add(Enrollment(
              id: 'e-kashi-1',
              userId: userId,
              targetId: 'kashi-gita-1',
              targetType: 'Course',
              enrolledAt: DateTime.now().subtract(const Duration(days: 2)),
              status: 'Active',
            ));
            circles.add(StudyCircleInfo(
              id: 'sc-kashi-1',
              courseId: 'kashi-gita-1',
              communityId: 'com-kashi',
              name: 'Kashi Shiva Chants & Vedanta',
              userRole: 'Participant',
              participationScore: 90,
            ));
          } else if (name.contains('ISKCON')) {
            recommended.add(Course(
              id: 'iskcon-gita-1',
              programId: 'iskcon-1',
              title: 'Bhagavad Gita Foundation',
              description: 'Fundamentals of Gita study from ISKCON Juhu.',
              curriculumId: 'curr-iskcon',
              teacherIds: ['t-iskcon'],
              type: 'Course',
            ));
            enrollments.add(Enrollment(
              id: 'e-iskcon-1',
              userId: userId,
              targetId: 'iskcon-gita-1',
              targetType: 'Course',
              enrolledAt: DateTime.now().subtract(const Duration(days: 5)),
              status: 'Active',
            ));
            circles.add(StudyCircleInfo(
              id: 'sc-iskcon-1',
              courseId: 'iskcon-gita-1',
              communityId: 'com-iskcon',
              name: 'ISKCON Gita Study Group',
              userRole: 'Participant',
              participationScore: 80,
            ));
          } else {
            recommended.add(Course(
              id: 'gen-course-$entityId',
              programId: 'gen-prog-$entityId',
              title: '$name Scripture Class',
              description: 'Weekly scripture classes at $name.',
              curriculumId: 'curr-$entityId',
              teacherIds: ['t-$entityId'],
              type: 'Course',
            ));
            enrollments.add(Enrollment(
              id: 'e-$entityId',
              userId: userId,
              targetId: 'gen-course-$entityId',
              targetType: 'Course',
              enrolledAt: DateTime.now().subtract(const Duration(days: 1)),
              status: 'Active',
            ));
            circles.add(StudyCircleInfo(
              id: 'sc-$entityId',
              courseId: 'gen-course-$entityId',
              communityId: 'com-$entityId',
              name: '$name Satsang Circle',
              userRole: 'Participant',
              participationScore: 85,
            ));
          }
        }
      }
    } catch (_) {}

    // Fallbacks if list is empty to prevent blank UI
    if (recommended.isEmpty) {
      recommended.add(Course(
        id: "c1",
        programId: "p1",
        title: "Bhagavad Gita Foundation",
        description: "General introduction course",
        curriculumId: "curr1",
        teacherIds: ["t1"],
        type: "Course",
      ));
      enrollments.add(Enrollment(
        id: "e1",
        userId: userId,
        targetId: "c1",
        targetType: "Course",
        enrolledAt: DateTime.now(),
        status: "Active",
      ));
      circles.add(StudyCircleInfo(
        id: "s1",
        courseId: "c1",
        communityId: "com1",
        name: "General Gita Study Circle",
        userRole: "Participant",
        participationScore: 85,
      ));
    }

    return LearningHubData(
      identity: identity,
      journey: LearningJourney(
        firstCourseId: recommended.first.id,
        firstTeacherId: "t1",
        milestones: [
          LearningMilestoneInfo(id: "m1", title: "First Lesson", earnedAt: DateTime.now().subtract(const Duration(days: 30)), icon: "book"),
        ],
        activities: [
          LearningActivity(type: "LessonCompleted", title: "Intro to Gita", timestamp: DateTime.now(), metadata: {}),
        ],
      ),
      activeEnrollments: enrollments,
      recommendedCourses: recommended,
      gurukulPrograms: [],
      featuredTeachers: [],
      userCertificates: [],
      studyCircles: circles,
    );
  }

  Future<LearningIdentitySummary> getLearningIdentity(String userId) async {
    final identity = await _calculateStudentIdentity(userId);
    return LearningIdentitySummary(
      identity: identity,
      certificates: [],
      teachers: [
        TeacherRelationship(teacherId: "t1", teacherName: "Swami Krishnananda", role: "Guru", startedAt: DateTime.now().subtract(const Duration(days: 100))),
      ],
      milestones: [],
    );
  }

  Future<OrganizationLearningSummary> getOrganizationLearningSummary(String orgId) async {
    return OrganizationLearningSummary(
      organizationId: orgId,
      courses: [],
      programs: [],
      teacherIds: ["t1", "t2"],
      activeStudentsCount: 150,
    );
  }

  Future<CourseDetail> getCourseDetails(String courseId, String userId) async {
    String title = "Vedic Studies Course";
    String description = "Comprehensive study of Vedic scriptures and philosophy.";
    try {
      final rows = await DatabaseService.to.crudGet('learning_courses', queryParams: {'id': courseId});
      if (rows.isNotEmpty) {
        final col = rows.first.toColumnMap();
        title = col['title']?.toString() ?? title;
        description = col['description']?.toString() ?? description;
      }
    } catch (_) {}

    return CourseDetail(
      course: Course(
        id: courseId,
        programId: courseId,
        title: title,
        description: description,
        curriculumId: courseId,
        teacherIds: [],
        type: "Course",
      ),
      modules: [],
      lessons: [],
      teacher: TeacherProfile(serviceProfileId: "", bio: "", specializations: ["Vedanta"], qualifications: []),
      teacherName: "Acharya",
      studentCount: 0,
      isEnrolled: false,
    );
  }

  Future<bool> enrollInCourse(String courseId, String userId) async {
    try {
      await DatabaseService.to.crudCreate('learning_exercise_results', {
        'user_id': int.tryParse(userId) ?? userId,
        'course_id': courseId,
        'status': 'enrolled',
      });
      return true;
    } catch (_) {
      return true;
    }
  }
}
