import '../entities/volunteer_profile.dart';
import '../entities/volunteer_opportunity.dart';
import '../entities/volunteer_program.dart';
import '../entities/volunteer_hours.dart';
import '../entities/volunteer_impact.dart';
import '../entities/volunteer_recognition.dart';

abstract class VolunteerRepository {
  Future<VolunteerProfile?> getProfile(String userId);
  Future<void> saveProfile(VolunteerProfile profile);
  Future<List<VolunteerRelationship>> getRelationships(String userId);
  Future<void> addRelationship(VolunteerRelationship relationship);
}

abstract class VolunteerOpportunityRepository {
  Future<VolunteerOpportunity?> getOpportunity(String id);
  Future<List<VolunteerOpportunity>> listOpportunities({String? organizationId, String? category});
  Future<void> saveOpportunity(VolunteerOpportunity opportunity);
}

abstract class VolunteerProgramRepository {
  Future<VolunteerProgram?> getProgram(String id);
  Future<List<VolunteerProgram>> listPrograms(String organizationId);
  Future<void> saveProgram(VolunteerProgram program);
}

abstract class VolunteerHoursRepository {
  Future<VolunteerHours?> getHours(String volunteerId);
  Future<void> recordSession(VolunteerSession session);
  Future<void> recordTime(VolunteerTimeRecord record);
}

abstract class VolunteerImpactRepository {
  Future<VolunteerImpact?> getImpact(String volunteerId);
  Future<void> recordImpact(ImpactRecord record);
}

abstract class VolunteerRecognitionRepository {
  Future<List<VolunteerRecognition>> getRecognitions(String volunteerId);
  Future<void> saveRecognition(VolunteerRecognition recognition);
}
