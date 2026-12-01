class FundAllocation {
  final String id;
  final String organizationId;
  final String campaignId;
  final double allocatedAmount;
  final String purpose;
  final DateTime allocatedAt;

  FundAllocation({
    required this.id,
    required this.organizationId,
    required this.campaignId,
    required this.allocatedAmount,
    required this.purpose,
    required this.allocatedAt,
  });
}

class FundUsage {
  final String id;
  final String allocationId;
  final double usedAmount;
  final String description;
  final DateTime usedAt;
  final String? receiptUrl;

  FundUsage({
    required this.id,
    required this.allocationId,
    required this.usedAmount,
    required this.description,
    required this.usedAt,
    this.receiptUrl,
  });
}

class ImpactDisclosure {
  final String id;
  final String organizationId;
  final String title;
  final String disclosureText;
  final DateTime disclosedAt;

  ImpactDisclosure({
    required this.id,
    required this.organizationId,
    required this.title,
    required this.disclosureText,
    required this.disclosedAt,
  });
}

class AuditReference {
  final String id;
  final String? allocationId;
  final String? usageId;
  final String auditorName;
  final String auditReportUrl;
  final DateTime auditedAt;

  AuditReference({
    required this.id,
    this.allocationId,
    this.usageId,
    required this.auditorName,
    required this.auditReportUrl,
    required this.auditedAt,
  });
}
