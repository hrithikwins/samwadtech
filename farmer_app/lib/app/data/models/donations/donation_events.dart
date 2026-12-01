import 'donation.dart';
import 'campaign.dart';
import 'impact.dart';
import 'recurring_donation.dart';

abstract class DonationEvent {
  final DateTime timestamp;
  DonationEvent({required this.timestamp});
}

class DonationCreated extends DonationEvent {
  final Donation donation;
  DonationCreated({required this.donation, required super.timestamp});
}

class DonationCompleted extends DonationEvent {
  final String donationId;
  final double amount;
  DonationCompleted({required this.donationId, required this.amount, required super.timestamp});
}

class CampaignCreated extends DonationEvent {
  final DonationCampaign campaign;
  CampaignCreated({required this.campaign, required super.timestamp});
}

class CampaignFunded extends DonationEvent {
  final String campaignId;
  final double addedAmount;
  final double totalAmount;
  CampaignFunded({required this.campaignId, required this.addedAmount, required this.totalAmount, required super.timestamp});
}

class ImpactReported extends DonationEvent {
  final DonationImpact impact;
  ImpactReported({required this.impact, required super.timestamp});
}

class SponsorRecognized extends DonationEvent {
  final String sponsorId;
  final String recognitionLevel;
  SponsorRecognized({required this.sponsorId, required this.recognitionLevel, required super.timestamp});
}

class RecurringDonationStarted extends DonationEvent {
  final RecurringDonation recurringDonation;
  RecurringDonationStarted({required this.recurringDonation, required super.timestamp});
}
