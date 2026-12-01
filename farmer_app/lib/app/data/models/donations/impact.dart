class DonationImpact {
  final String id;
  final String? donationId;
  final String? campaignId;
  final String metricName; // e.g., Meals Served, Students Supported
  final double metricValue;
  final String? unit;
  final DateTime recordedAt;

  DonationImpact({
    required this.id,
    this.donationId,
    this.campaignId,
    required this.metricName,
    required this.metricValue,
    this.unit,
    required this.recordedAt,
  });
}

class ImpactReport {
  final String id;
  final String campaignId;
  final String title;
  final String content;
  final List<String> evidenceUrls; // e.g., photos, documents
  final DateTime publishedAt;

  ImpactReport({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.content,
    this.evidenceUrls = const [],
    required this.publishedAt,
  });
}

class ImpactMetric {
  final String name;
  final String description;
  final String iconUrl;

  ImpactMetric({
    required this.name,
    required this.description,
    required this.iconUrl,
  });
}

class ImpactEvidence {
  final String impactReportId;
  final String evidenceUrl;
  final String type; // image, video, document
  final String? caption;

  ImpactEvidence({
    required this.impactReportId,
    required this.evidenceUrl,
    required this.type,
    this.caption,
  });
}
