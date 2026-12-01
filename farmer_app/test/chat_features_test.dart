import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_markdown.dart';
import 'package:dharma_kendra/app/data/services/offline_sync_service.dart';
import 'package:dharma_kendra/app/data/services/google_drive_backup_service.dart';
import 'package:dharma_kendra/app/core/constants/dharma_roles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    DharmaTypography.isTestMode = true;
    const MethodChannel channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return Directory.systemTemp.path;
    });

    await GetStorage.init();
    await GetStorage.init('chat_features_test');
  });

  group('DharmaMarkdown Formatting Engine', () {
    testWidgets('Renders plain text correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DharmaMarkdown(text: 'Om Namah Shivaya'),
          ),
        ),
      );

      expect(find.byType(DharmaMarkdown), findsOneWidget);
      expect(find.byType(RichText), findsOneWidget);
    });

    testWidgets('Parses WhatsApp-style bold formatting (*bold*)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DharmaMarkdown(text: 'Jai *Shree* Ram'),
          ),
        ),
      );

      expect(find.byType(DharmaMarkdown), findsOneWidget);
      expect(find.textContaining('Shree'), findsWidgets);
    });

    testWidgets('Parses italic formatting (_italic_)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DharmaMarkdown(text: 'Dharma _Kshetra_'),
          ),
        ),
      );

      expect(find.byType(DharmaMarkdown), findsOneWidget);
      expect(find.textContaining('Kshetra'), findsWidgets);
    });

    testWidgets('Parses strikethrough formatting (~strikethrough~)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DharmaMarkdown(text: 'Maya ~illusion~'),
          ),
        ),
      );

      expect(find.byType(DharmaMarkdown), findsOneWidget);
      expect(find.textContaining('illusion'), findsWidgets);
    });

    testWidgets('Parses inline code (`code`)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DharmaMarkdown(text: 'Run `chant()` daily'),
          ),
        ),
      );

      expect(find.byType(DharmaMarkdown), findsOneWidget);
      expect(find.textContaining('chant()'), findsWidgets);
    });

    testWidgets('Renders blockquote (> quote)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DharmaMarkdown(text: '> Sarve Bhavantu Sukhinah'),
          ),
        ),
      );

      expect(find.byType(DharmaMarkdown), findsOneWidget);
    });
  });

  group('OfflineSyncService Delivery Status & Outbox', () {
    late OfflineSyncService syncService;

    setUp(() {
      Get.reset();
      syncService = OfflineSyncService();
      Get.put(syncService);
    });

    test('Transitions message delivery status: pending -> sent -> delivered -> read', () {
      const testMsgId = 'msg_unit_test_108';

      // 1. Mark pending
      syncService.markMessageStatus(testMsgId, MessageDeliveryStatus.pending);
      expect(syncService.messageStatusUpdates[testMsgId], MessageDeliveryStatus.pending);

      // 2. Mark sent
      syncService.markMessageStatus(testMsgId, MessageDeliveryStatus.sent);
      expect(syncService.messageStatusUpdates[testMsgId], MessageDeliveryStatus.sent);

      // 3. Mark delivered
      syncService.markMessageStatus(testMsgId, MessageDeliveryStatus.delivered);
      expect(syncService.messageStatusUpdates[testMsgId], MessageDeliveryStatus.delivered);

      // 4. Mark read
      syncService.markMessageStatus(testMsgId, MessageDeliveryStatus.read);
      expect(syncService.messageStatusUpdates[testMsgId], MessageDeliveryStatus.read);
    });

    test('Enqueues outgoing message locally in outbox', () async {
      const msgId = 'msg_outbox_test_1';
      final msgData = {
        'messageId': msgId,
        'content': 'Namaste Prabhu',
        'type': 'text',
        'timestamp': DateTime.now().toIso8601String(),
      };

      await syncService.enqueueOutgoingMessage(
        currentUserId: 'devotee_42',
        targetUserId: 'temple_admin_1',
        messageData: msgData,
      );

      expect(syncService.messageStatusUpdates[msgId], MessageDeliveryStatus.pending);
    });
  });

  group('GoogleDriveBackupService Settings & Bundling', () {
    late GoogleDriveBackupService backupService;

    setUp(() {
      Get.reset();
      backupService = GoogleDriveBackupService();
      Get.put(backupService);
    });

    test('Updates backup preferences correctly', () {
      backupService.updateFrequency(BackupFrequency.weekly);
      expect(backupService.frequency.value, BackupFrequency.weekly);

      backupService.toggleWifiOnly(false);
      expect(backupService.wifiOnly.value, false);

      backupService.toggleIncludeVideos(true);
      expect(backupService.includeVideos.value, true);

      backupService.toggleE2EE(true);
      expect(backupService.endToEndEncrypted.value, true);
    });

    test('Bundles local chats into structured archive map', () {
      final archive = backupService.generateChatArchive();
      expect(archive, isNotEmpty);
      expect(archive['archive_version'], '1.0');
      expect(archive.containsKey('payload'), true);
      expect(archive.containsKey('created_at'), true);
    });

    test('Initializes with null connectedEmail and clears cleanly on signOutGoogle', () async {
      expect(backupService.connectedEmail.value, isNull);
      await backupService.signOutGoogle();
      expect(backupService.connectedEmail.value, isNull);
      expect(backupService.googleUser.value, isNull);
    });
  });

  group('DharmaRoles Classification & Taxonomy Verification', () {
    test('SEEKER and PILGRIM are buddies and not consultants', () {
      expect(DharmaRoles.isBuddy('SEEKER'), isTrue);
      expect(DharmaRoles.isConsultant('SEEKER'), isFalse);

      expect(DharmaRoles.isBuddy('PILGRIM'), isTrue);
      expect(DharmaRoles.isConsultant('PILGRIM'), isFalse);
    });

    test('VOLUNTEER is strictly a buddy and never a consultant', () {
      expect(DharmaRoles.isBuddy('VOLUNTEER'), isTrue);
      expect(DharmaRoles.isConsultant('VOLUNTEER'), isFalse);
      expect(DharmaRoles.displayLabel('VOLUNTEER'), 'Sewa Volunteer');
      expect(DharmaRoles.passportBadge('VOLUNTEER'), 'Seva Warrior');
    });

    test('PANDIT is strictly a consultant and not a buddy', () {
      expect(DharmaRoles.isConsultant('PANDIT'), isTrue);
      expect(DharmaRoles.isBuddy('PANDIT'), isFalse);
      expect(DharmaRoles.displayLabel('PANDIT'), 'Pandit / Acharya');
      expect(DharmaRoles.passportBadge('PANDIT'), 'Dharma Acharya');
    });

    test('Explorer category users are classified as buddies', () {
      expect(DharmaRoles.isBuddy('SEEKER', category: 'explorer'), isTrue);
      expect(DharmaRoles.displayLabel('SEEKER', category: 'explorer'), 'Explorer');
      expect(DharmaRoles.passportBadge('SEEKER', category: 'explorer'), 'Dharma Explorer');
    });

    test('Future specialist roles are classified as consultants', () {
      for (final role in ['ASTROLOGER', 'YOGA_INSTRUCTOR', 'AYURVEDA_ACHARYA', 'ACHARYA', 'PUJARI', 'PRIEST', 'TEACHER']) {
        expect(DharmaRoles.isConsultant(role), isTrue, reason: '$role should be a consultant');
        expect(DharmaRoles.isBuddy(role), isFalse, reason: '$role should not be a buddy');
      }
    });
  });
}
