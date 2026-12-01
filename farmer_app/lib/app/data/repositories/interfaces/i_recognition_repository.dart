import '../../models/donations/donation.dart';
import '../../models/donations/sponsorship.dart';

abstract class IRecognitionRepository {
  Future<List<DonationRecognition>> getRecognitionsByDonor(String donorId);
  Future<void> saveRecognition(DonationRecognition recognition);
  Future<List<SponsorRecognition>> getSponsorRecognitions(String sponsorshipId);
  Future<void> saveSponsorRecognition(SponsorRecognition recognition);
}
