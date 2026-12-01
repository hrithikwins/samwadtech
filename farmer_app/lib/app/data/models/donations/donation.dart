class DonationCategory {
  final String id;
  final String name;
  final String? description;

  DonationCategory({
    required this.id,
    required this.name,
    this.description,
  });

  // Common categories as constants for easy reference in code,
  // but the system supports dynamic categories from DB.
  static const String templeDonation = 'temple_donation';
  static const String annadanam = 'annadanam';
  static const String gauSeva = 'gau_seva';
  static const String education = 'education';
  static const String gurukulSupport = 'gurukul_support';
  static const String templeConstruction = 'temple_construction';
  static const String yajnaSponsorship = 'yajna_sponsorship';
  static const String festivalSponsorship = 'festival_sponsorship';
  static const String scholarship = 'scholarship';
  static const String pilgrimageSupport = 'pilgrimage_support';
  static const String communityWelfare = 'community_welfare';
  static const String emergencyRelief = 'emergency_relief';
  static const String generalDonation = 'general_donation';
}

class Donation {
  final String id;
  final String donorId;
  final String? organizationId; // Reference to temple_core or institutional_governance
  final String? campaignId;
  final double amount;
  final String currency;
  final String categoryId; // Changed from enum to String ID
  final DateTime timestamp;
  final String? purpose;
  final String status; // pending, completed, failed
  final bool isAnonymous;

  Donation({
    required this.id,
    required this.donorId,
    this.organizationId,
    this.campaignId,
    required this.amount,
    this.currency = 'INR',
    required this.categoryId,
    required this.timestamp,
    this.purpose,
    required this.status,
    this.isAnonymous = false,
  });
}

class DonationAllocation {
  final String id;
  final String donationId;
  final String causeId;
  final double amount;
  final DateTime allocatedAt;

  DonationAllocation({
    required this.id,
    required this.donationId,
    required this.causeId,
    required this.amount,
    required this.allocatedAt,
  });
}

class DonationReceipt {
  final String id;
  final String donationId;
  final String receiptNumber;
  final DateTime issuedAt;
  final String? pdfUrl;

  DonationReceipt({
    required this.id,
    required this.donationId,
    required this.receiptNumber,
    required this.issuedAt,
    this.pdfUrl,
  });
}

class DonationRecognition {
  final String id;
  final String donationId;
  final String donorId;
  final String recognitionTier; // e.g., Patron, Benefactor
  final DateTime recognizedAt;

  DonationRecognition({
    required this.id,
    required this.donationId,
    required this.donorId,
    required this.recognitionTier,
    required this.recognizedAt,
  });
}
