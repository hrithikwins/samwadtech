enum SponsorshipType {
  pujaSponsor,
  festivalSponsor,
  yajnaSponsor,
  courseSponsor,
  pilgrimageSponsor,
  studentSponsor,
  templeSponsor,
}

class Sponsorship {
  final String id;
  final String sponsorId;
  final String sponsoredEntityId;
  final String sponsoredEntityType; // e.g., Event, Person, Program
  final SponsorshipType type;
  final double amount;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;

  Sponsorship({
    required this.id,
    required this.sponsorId,
    required this.sponsoredEntityId,
    required this.sponsoredEntityType,
    required this.type,
    required this.amount,
    required this.startDate,
    this.endDate,
    required this.status,
  });
}

class SponsorRecognition {
  final String id;
  final String sponsorshipId;
  final String recognitionLevel; // e.g., Gold, Silver, Bronze
  final bool isPublic;
  final String? customNote;

  SponsorRecognition({
    required this.id,
    required this.sponsorshipId,
    required this.recognitionLevel,
    this.isPublic = true,
    this.customNote,
  });
}
