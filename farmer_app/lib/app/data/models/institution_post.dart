import 'dart:convert';

enum InstitutionPostType {
  program,
  event,
  seva,
  poll,
  announcement;

  static InstitutionPostType fromString(String val) {
    switch (val) {
      case 'program':
        return InstitutionPostType.program;
      case 'event':
        return InstitutionPostType.event;
      case 'seva':
        return InstitutionPostType.seva;
      case 'poll':
        return InstitutionPostType.poll;
      case 'announcement':
      default:
        return InstitutionPostType.announcement;
    }
  }

  String toJsonString() => name;
}

class InstitutionWing {
  final String id;
  final String institutionId;
  final String wingKey;
  final String name;
  final bool isActive;

  InstitutionWing({
    required this.id,
    required this.institutionId,
    required this.wingKey,
    required this.name,
    required this.isActive,
  });

  factory InstitutionWing.fromJson(Map<String, dynamic> json) {
    return InstitutionWing(
      id: json['id'] as String? ?? '',
      institutionId: json['institution_id'] as String? ?? '',
      wingKey: json['wing_key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

class InstitutionPost {
  final String id;
  final String institutionId;
  final String? wingId;
  final String? wingName;
  final InstitutionPostType postType;
  final String title;
  final String? subtitle;
  final Map<String, dynamic> metadata;
  final int memberCount;
  final bool pinned;
  final int? createdBy;
  final DateTime createdAt;

  InstitutionPost({
    required this.id,
    required this.institutionId,
    this.wingId,
    this.wingName,
    required this.postType,
    required this.title,
    this.subtitle,
    required this.metadata,
    required this.memberCount,
    required this.pinned,
    this.createdBy,
    required this.createdAt,
  });

  factory InstitutionPost.fromJson(Map<String, dynamic> json) {
    final metaRaw = json['metadata'];
    Map<String, dynamic> meta = {};
    if (metaRaw is Map) {
      meta = Map<String, dynamic>.from(metaRaw);
    } else if (metaRaw is String && metaRaw.isNotEmpty) {
      try {
        meta = Map<String, dynamic>.from(jsonDecode(metaRaw));
      } catch (_) {}
    }

    DateTime parsedDate;
    if (json['created_at'] != null) {
      try {
        parsedDate = DateTime.parse(json['created_at'].toString()).toLocal();
      } catch (_) {
        parsedDate = DateTime.now();
      }
    } else {
      parsedDate = DateTime.now();
    }

    return InstitutionPost(
      id: json['id'] as String? ?? '',
      institutionId: json['institution_id'] as String? ?? '',
      wingId: json['wing_id'] as String?,
      wingName: json['wing_name'] as String?,
      postType: InstitutionPostType.fromString(json['post_type'] as String? ?? ''),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      metadata: meta,
      memberCount: json['member_count'] as int? ?? 0,
      pinned: json['pinned'] as bool? ?? false,
      createdBy: json['created_by'] as int?,
      createdAt: parsedDate,
    );
  }
}

class InstitutionMembership {
  final String id;
  final String institutionId;
  final int userId;
  final String status;
  final DateTime enrolledAt;

  InstitutionMembership({
    required this.id,
    required this.institutionId,
    required this.userId,
    required this.status,
    required this.enrolledAt,
  });

  factory InstitutionMembership.fromJson(Map<String, dynamic> json) {
    return InstitutionMembership(
      id: json['id'] as String? ?? '',
      institutionId: json['institution_id'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      status: json['status'] as String? ?? 'enrolled',
      enrolledAt: json['enrolled_at'] != null
          ? DateTime.parse(json['enrolled_at'].toString()).toLocal()
          : DateTime.now(),
    );
  }
}
