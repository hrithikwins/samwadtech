import '../entities/knowledge_verification.dart';

abstract class ICitationRepository {
  Future<List<Citation>> getCitations(String targetId);
  Future<void> saveCitation(Citation citation);
  Future<void> verifyCitation(String citationId, CitationVerification verification);
  Future<List<CitationRelationship>> getCitationRelationships();
}
