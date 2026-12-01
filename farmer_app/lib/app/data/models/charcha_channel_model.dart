class CharchaChannelModel {
  final int id;
  final int communityId;
  final String name;
  final String channelType; // verification_vc, voice_channel, text_channel
  final String? description;
  final int position;
  final bool isLocked;
  final Map<String, dynamic>? liveSession;

  CharchaChannelModel({
    required this.id,
    required this.communityId,
    required this.name,
    required this.channelType,
    this.description,
    this.position = 0,
    this.isLocked = false,
    this.liveSession,
  });

  bool get isVerificationVc => channelType == 'verification_vc';
  bool get isVoiceChannel => channelType == 'voice_channel';
  bool get isTextChannel => channelType == 'text_channel';
  bool get hasActiveSession => liveSession != null && liveSession!['status'] == 'live';

  factory CharchaChannelModel.fromJson(Map<String, dynamic> json) {
    return CharchaChannelModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      communityId: json['community_id'] is int ? json['community_id'] : int.tryParse(json['community_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      channelType: json['channel_type']?.toString() ?? 'text_channel',
      description: json['description']?.toString(),
      position: json['position'] is int ? json['position'] : int.tryParse(json['position']?.toString() ?? '0') ?? 0,
      isLocked: json['is_locked'] == true,
      liveSession: json['live_session'] is Map ? Map<String, dynamic>.from(json['live_session']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'community_id': communityId,
    'name': name,
    'channel_type': channelType,
    'description': description,
    'position': position,
    'is_locked': isLocked,
    'live_session': liveSession,
  };
}
