import '../entities/conversation.dart';
import '../entities/message.dart';
import '../entities/channel.dart';
import '../entities/announcement_broadcast.dart';
import '../entities/live_communication.dart';
import '../entities/moderation.dart';

abstract class CommunicationEngine {
  // Conversation Management
  Future<Conversation> createConversation(Conversation conversation);
  Future<void> joinConversation(String conversationId, String userId);

  // Messaging
  Future<Message> sendMessage(Message message);
  Future<List<Message>> getMessageHistory(String conversationId);

  // Channels
  Future<Channel> createChannel(Channel channel);

  // Announcements & Broadcasts
  Future<Announcement> publishAnnouncement(Announcement announcement);
  Future<Broadcast> sendBroadcast(Broadcast broadcast);

  // Live Communication
  Future<VoiceSpace> createVoiceSpace(VoiceSpace voiceSpace);
  Future<Livestream> scheduleLivestream(Livestream livestream);

  // Moderation
  Future<void> reportContent(ModerationReport report);
  Future<void> takeModerationAction(ModerationAction action);
}
