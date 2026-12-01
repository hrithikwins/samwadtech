import 'package:get/get.dart';
import '../models/learning/learning_models.dart';

class LearningActivityService extends GetxService {
  static LearningActivityService get to => Get.find();

  void emitActivity(LearningActivity activity) {
    // Logic to send activity to Activity Engine
    print("Emitting Learning Activity: ${activity.type} - ${activity.title}");
    // This will be consumed by ActivityAggregateService in the future
  }

  void logCourseStarted(String courseId, String title) {
    emitActivity(LearningActivity(
      type: "CourseStarted",
      title: "Started Course: $title",
      timestamp: DateTime.now(),
      metadata: {"courseId": courseId},
    ));
  }

  void logLessonCompleted(String lessonId, String title) {
    emitActivity(LearningActivity(
      type: "LessonCompleted",
      title: "Completed Lesson: $title",
      timestamp: DateTime.now(),
      metadata: {"lessonId": lessonId},
    ));
  }

  void logCertificateEarned(String certificateId, String title) {
    emitActivity(LearningActivity(
      type: "CertificateEarned",
      title: "Earned Certificate: $title",
      timestamp: DateTime.now(),
      metadata: {"certificateId": certificateId},
    ));
  }
}
