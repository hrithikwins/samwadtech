import 'package:flutter_test/flutter_test.dart';
import 'package:dharma_kendra/app/core/constants/charcha_roles.dart';
import 'package:dharma_kendra/app/data/models/charcha_community_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_channel_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_message_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_member_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_participant_model.dart';

void main() {
  group('CharchaRoles Classification & Permissions', () {
    test('guest has restricted channel access and no moderation power', () {
      expect(CharchaRoles.canAccessChannels(CharchaRoles.guest), isFalse);
      expect(CharchaRoles.isModOrAdmin(CharchaRoles.guest), isFalse);
      expect(CharchaRoles.displayLabel(CharchaRoles.guest), 'Guest');
    });

    test('member has channel access but no moderation power', () {
      expect(CharchaRoles.canAccessChannels(CharchaRoles.member), isTrue);
      expect(CharchaRoles.isModOrAdmin(CharchaRoles.member), isFalse);
      expect(CharchaRoles.displayLabel(CharchaRoles.member), 'Verified Member');
    });

    test('mod has channel access and moderation power', () {
      expect(CharchaRoles.canAccessChannels(CharchaRoles.mod), isTrue);
      expect(CharchaRoles.isModOrAdmin(CharchaRoles.mod), isTrue);
      expect(CharchaRoles.displayLabel(CharchaRoles.mod), 'Moderator');
    });

    test('admin has full channel access and moderation power', () {
      expect(CharchaRoles.canAccessChannels(CharchaRoles.admin), isTrue);
      expect(CharchaRoles.isModOrAdmin(CharchaRoles.admin), isTrue);
      expect(CharchaRoles.displayLabel(CharchaRoles.admin), 'Community Admin');
    });

    test('null or invalid role defaults safely to guest permissions', () {
      expect(CharchaRoles.canAccessChannels(null), isFalse);
      expect(CharchaRoles.isModOrAdmin(null), isFalse);
      expect(CharchaRoles.displayLabel(null), 'Guest');
      expect(CharchaRoles.canAccessChannels('unknown'), isFalse);
      expect(CharchaRoles.isModOrAdmin('unknown'), isFalse);
    });
  });

  group('CharchaCommunityModel serialization & logic', () {
    test('parses community json correctly', () {
      final json = {
        'id': 1,
        'name': 'Hinduism',
        'slug': 'hinduism',
        'description': 'Daily satsang',
        'topic': 'Dharma & Sadhana',
        'is_active': true,
        'member_count': 42,
        'my_role': 'member',
      };

      final community = CharchaCommunityModel.fromJson(json);
      expect(community.id, 1);
      expect(community.name, 'Hinduism');
      expect(community.slug, 'hinduism');
      expect(community.memberCount, 42);
      expect(community.isMemberOrAbove, isTrue);
      expect(community.isModOrAdmin, isFalse);
      expect(community.isGuest, isFalse);
    });

    test('guest community membership flags', () {
      final json = {
        'id': 2,
        'name': 'Galactic Gene',
        'slug': 'galactic-gene',
        'my_role': 'guest',
      };

      final community = CharchaCommunityModel.fromJson(json);
      expect(community.isGuest, isTrue);
      expect(community.isMemberOrAbove, isFalse);
      expect(community.isModOrAdmin, isFalse);
    });
  });

  group('CharchaChannelModel channel types & access control', () {
    test('verification_vc is correctly recognized and not locked for guest', () {
      final json = {
        'id': 101,
        'community_id': 1,
        'name': 'verification-vc',
        'channel_type': 'verification_vc',
        'is_locked': false,
      };

      final channel = CharchaChannelModel.fromJson(json);
      expect(channel.isVerificationVc, isTrue);
      expect(channel.isVoiceChannel, isFalse);
      expect(channel.isTextChannel, isFalse);
      expect(channel.isLocked, isFalse);
    });

    test('voice_channel and locked status for unverified', () {
      final json = {
        'id': 102,
        'community_id': 1,
        'name': 'satsang-huddle',
        'channel_type': 'voice_channel',
        'is_locked': true,
        'live_session': {'status': 'live', 'allow_video': true},
      };

      final channel = CharchaChannelModel.fromJson(json);
      expect(channel.isVoiceChannel, isTrue);
      expect(channel.isLocked, isTrue);
      expect(channel.hasActiveSession, isTrue);
    });

    test('text_channel serialization', () {
      final json = {
        'id': 103,
        'community_id': 1,
        'name': 'general',
        'channel_type': 'text_channel',
        'is_locked': false,
      };

      final channel = CharchaChannelModel.fromJson(json);
      expect(channel.isTextChannel, isTrue);
      expect(channel.isLocked, isFalse);
    });
  });

  group('CharchaMessageModel & CharchaMemberModel', () {
    test('CharchaMessageModel parses properly', () {
      final json = {
        'id': 501,
        'channel_id': 101,
        'sender_id': 10,
        'sender_name': 'Ramesh Kumar',
        'sender_username': 'ramesh',
        'content': 'Pranam everyone in the huddle 🙏',
        'message_type': 'text',
        'inserted_at': '2026-09-18T00:00:00Z',
      };

      final msg = CharchaMessageModel.fromJson(json);
      expect(msg.id, 501);
      expect(msg.senderName, 'Ramesh Kumar');
      expect(msg.content, 'Pranam everyone in the huddle 🙏');
    });

    test('CharchaMemberModel handles roles & verification timestamps', () {
      final json = {
        'id': 77,
        'user_id': 12,
        'name': 'Anand Mod',
        'username': 'anand_mod',
        'role': 'mod',
        'joined_at': '2026-09-15T12:00:00Z',
        'verified_at': '2026-09-15T12:05:00Z',
      };

      final member = CharchaMemberModel.fromJson(json);
      expect(member.isMod, isTrue);
      expect(member.isAdmin, isFalse);
      expect(member.verifiedAt, isNotNull);
    });

    test('CharchaParticipantModel parses and handles presence & speaking status', () {
      final json = {
        'user_id': 21565,
        'name': 'Hrithik',
        'username': 'hrithikwins_darshan',
        'role': 'admin',
        'is_mic_on': true,
        'is_speaking': true,
      };

      final participant = CharchaParticipantModel.fromJson(json, currentUserId: 21565);
      expect(participant.userId, 21565);
      expect(participant.name, 'Hrithik');
      expect(participant.isAdmin, isTrue);
      expect(participant.isModOrAdmin, isTrue);
      expect(participant.isMe, isTrue);
      expect(participant.isMicOn, isTrue);
      expect(participant.isSpeaking, isTrue);

      final updated = participant.copyWith(isSpeaking: false, isMicOn: false);
      expect(updated.isSpeaking, isFalse);
      expect(updated.isMicOn, isFalse);
      expect(updated.name, 'Hrithik');
    });
  });
}
