import '../../models/donations/donation.dart';

abstract class IDonationRepository {
  Future<Donation> getDonationById(String id);
  Future<List<Donation>> getDonationsByDonor(String donorId);
  Future<List<Donation>> getDonationsByOrganization(String organizationId);
  Future<void> saveDonation(Donation donation);
  Future<List<DonationCategory>> getCategories();
}
