class CharchaMemberModel {
  final int id;
  final int userId;
  final String name;
  final String username;
  final String role; // guest, member, mod, admin
  final DateTime? joinedAt;
  final DateTime? verifiedAt;

  CharchaMemberModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.username,
    required this.role,
    this.joinedAt,
    this.verifiedAt,
  });

  bool get isGuest => role == 'guest';
  bool get isMember => role == 'member';
  bool get isMod => role == 'mod';
  bool get isAdmin => role == 'admin';

  factory CharchaMemberModel.fromJson(Map<String, dynamic> json) {
    return CharchaMemberModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Seeker',
      username: json['username']?.toString() ?? 'seeker',
      role: json['role']?.toString() ?? 'guest',
      joinedAt: json['joined_at'] != null ? DateTime.tryParse(json['joined_at'].toString()) : null,
      verifiedAt: json['verified_at'] != null ? DateTime.tryParse(json['verified_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'username': username,
    'role': role,
    'joined_at': joinedAt?.toIso8601String(),
    'verified_at': verifiedAt?.toIso8601String(),
  };
}
