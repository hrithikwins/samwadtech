import '../entities/conversation.dart';
import '../entities/message.dart';
import '../entities/channel.dart';
import '../entities/announcement_broadcast.dart';
import '../entities/live_communication.dart';

abstract class ConversationRepository {
  Future<Conversation?> getById(String id);
  Future<List<Conversation>> getByUserId(String userId);
  Future<void> save(Conversation conversation);
  Future<void> addMember(ConversationMember member);
}

abstract class MessageRepository {
  Future<Message?> getById(String id);
  Future<List<Message>> getByConversationId(String conversationId, {int limit, String? beforeId});
  Future<void> save(Message message);
  Future<void> delete(String id);
}

abstract class ChannelRepository {
  Future<Channel?> getById(String id);
  Future<List<Channel>> getByOwner(String ownerId, String ownerType);
  Future<void> save(Channel channel);
  Future<void> addMember(ChannelMember member);
}

abstract class AnnouncementRepository {
  Future<Announcement?> getById(String id);
  Future<List<Announcement>> getActiveAnnouncements(String ownerId, String ownerType);
  Future<void> save(Announcement announcement);
}

abstract class BroadcastRepository {
  Future<Broadcast?> getById(String id);
  Future<List<Broadcast>> getBySender(String senderId);
  Future<void> save(Broadcast broadcast);
}

abstract class VoiceSpaceRepository {
  Future<VoiceSpace?> getById(String id);
  Future<List<VoiceSpace>> getActiveVoiceSpaces();
  Future<void> save(VoiceSpace voiceSpace);
}
