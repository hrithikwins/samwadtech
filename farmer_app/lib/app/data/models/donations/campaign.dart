class DonationCampaign {
  final String id;
  final String organizationId;
  final String title;
  final String description;
  final double targetAmount;
  final double currentAmount;
  final DateTime startDate;
  final DateTime? endDate;
  final String status; // active, completed, paused
  final String? imageUrl;

  DonationCampaign({
    required this.id,
    required this.organizationId,
    required this.title,
    required this.description,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.startDate,
    this.endDate,
    required this.status,
    this.imageUrl,
  });
}

class CampaignGoal {
  final String id;
  final String campaignId;
  final String title;
  final double targetAmount;
  final bool isPrimary;

  CampaignGoal({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.targetAmount,
    this.isPrimary = true,
  });
}

class CampaignMilestone {
  final String id;
  final String campaignId;
  final String title;
  final String description;
  final double amountThreshold;
  final bool isReached;
  final DateTime? reachedAt;

  CampaignMilestone({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.description,
    required this.amountThreshold,
    this.isReached = false,
    this.reachedAt,
  });
}

class CampaignProgress {
  final String campaignId;
  final double percentage;
  final int donorCount;
  final DateTime lastUpdatedAt;

  CampaignProgress({
    required this.campaignId,
    required this.percentage,
    required this.donorCount,
    required this.lastUpdatedAt,
  });
}

class CampaignBeneficiary {
  final String id;
  final String campaignId;
  final String name;
  final String type; // e.g., Individual, Community, Animal, Site
  final String? description;

  CampaignBeneficiary({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.type,
    this.description,
  });
}
