class CharchaMessageModel {
  final int id;
  final int channelId;
  final int senderId;
  final String senderName;
  final String senderUsername;
  final String content;
  final String messageType;
  final int? replyToId;
  final DateTime insertedAt;

  CharchaMessageModel({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    required this.senderUsername,
    required this.content,
    this.messageType = 'text',
    this.replyToId,
    required this.insertedAt,
  });

  factory CharchaMessageModel.fromJson(Map<String, dynamic> json) {
    return CharchaMessageModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      channelId: json['channel_id'] is int ? json['channel_id'] : int.tryParse(json['channel_id']?.toString() ?? '0') ?? 0,
      senderId: json['sender_id'] is int ? json['sender_id'] : int.tryParse(json['sender_id']?.toString() ?? '0') ?? 0,
      senderName: json['sender_name']?.toString() ?? 'Seeker',
      senderUsername: json['sender_username']?.toString() ?? 'seeker',
      content: json['content']?.toString() ?? '',
      messageType: json['message_type']?.toString() ?? 'text',
      replyToId: json['reply_to_id'] is int ? json['reply_to_id'] : int.tryParse(json['reply_to_id']?.toString() ?? ''),
      insertedAt: json['inserted_at'] != null ? DateTime.tryParse(json['inserted_at'].toString()) ?? DateTime.now() : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'channel_id': channelId,
    'sender_id': senderId,
    'sender_name': senderName,
    'sender_username': senderUsername,
    'content': content,
    'message_type': messageType,
    'reply_to_id': replyToId,
    'inserted_at': insertedAt.toIso8601String(),
  };
}
