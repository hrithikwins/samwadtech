class Review {
  final String id;
  final String targetId;
  final String targetType; // Provider, Course, Event, etc.
  final String reviewerId;
  final String category;
  final double rating;
  final String? comment;
  final List<ReviewEvidence> evidence;
  final ReviewOutcome? outcome;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.targetId,
    required this.targetType,
    required this.reviewerId,
    required this.category,
    required this.rating,
    this.comment,
    this.evidence = const [],
    this.outcome,
    required this.createdAt,
  });
}

class ReviewCategory {
  final String id;
  final String name;
  final String description;

  const ReviewCategory({
    required this.id,
    required this.name,
    required this.description,
  });
}

class ReviewEvidence {
  final String id;
  final String type; // Image, Document, Link
  final String url;

  const ReviewEvidence({
    required this.id,
    required this.type,
    required this.url,
  });
}

class ReviewOutcome {
  final String id;
  final String reviewId;
  final String status; // Approved, Rejected, Flagged
  final String? reason;
  final DateTime processedAt;

  const ReviewOutcome({
    required this.id,
    required this.reviewId,
    required this.status,
    this.reason,
    required this.processedAt,
  });
}
