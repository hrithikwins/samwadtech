class CharchaParticipantModel {
  final int userId;
  final String name;
  final String username;
  final String role; // guest, member, mod, admin
  final bool isMicOn;
  final bool isSpeaking;
  final bool isMe;

  CharchaParticipantModel({
    required this.userId,
    required this.name,
    required this.username,
    required this.role,
    this.isMicOn = false,
    this.isSpeaking = false,
    this.isMe = false,
  });

  bool get isGuest => role == 'guest';
  bool get isMember => role == 'member';
  bool get isMod => role == 'mod';
  bool get isAdmin => role == 'admin';
  bool get isModOrAdmin => role == 'mod' || role == 'admin';

  CharchaParticipantModel copyWith({
    int? userId,
    String? name,
    String? username,
    String? role,
    bool? isMicOn,
    bool? isSpeaking,
    bool? isMe,
  }) {
    return CharchaParticipantModel(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      username: username ?? this.username,
      role: role ?? this.role,
      isMicOn: isMicOn ?? this.isMicOn,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isMe: isMe ?? this.isMe,
    );
  }

  factory CharchaParticipantModel.fromJson(Map<String, dynamic> json, {int? currentUserId}) {
    final uid = json['user_id'] is int
        ? json['user_id']
        : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0;

    return CharchaParticipantModel(
      userId: uid,
      name: json['name']?.toString() ?? 'Devotee',
      username: json['username']?.toString() ?? 'devotee',
      role: json['role']?.toString() ?? 'guest',
      isMicOn: json['is_mic_on'] == true,
      isSpeaking: json['is_speaking'] == true,
      isMe: currentUserId != null && uid == currentUserId,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'name': name,
    'username': username,
    'role': role,
    'is_mic_on': isMicOn,
    'is_speaking': isSpeaking,
  };
}
