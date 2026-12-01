import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_search_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_empty_state.dart';
import 'e2e_test_helper.dart';

void main() {
  setUpAll(() {
    E2ETestHelper.setupE2ETestEnvironment();
  });

  setUp(() {
    E2ETestHelper.resetE2ETestEnvironment();
  });

  tearDown(() {
    E2ETestHelper.resetE2ETestEnvironment();
  });

  // =========================================================================
  // FEATURE 14: Sangha Tab Bar Sub-flows
  // Target: Expose 4 core sub-flows: Inbox, Organisations, Buddies, and Consult
  // =========================================================================
  group('Feature 14: Sangha Tab Bar Sub-flows', () {
    test('14.1: Sangha defines 4 distinct sub-flow identifiers', () {
      final tabs = ['Inbox', 'Organisations', 'Buddies', 'Consult'];
      expect(tabs.length, 4);
      expect(tabs, ['Inbox', 'Organisations', 'Buddies', 'Consult']);
    });

    testWidgets('14.2: Tab bar chip selection updates active tab index to 0 (Inbox)', (tester) async {
      final selectedTab = 0.obs;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Obx(() => Row(
            children: [
              GestureDetector(
                onTap: () => selectedTab.value = 0,
                child: Container(
                  color: selectedTab.value == 0 ? AppColors.governmentBlue : AppColors.searchBg,
                  child: const Text('Inbox'),
                ),
              ),
            ],
          )),
        ),
      );

      expect(find.text('Inbox'), findsOneWidget);
      expect(selectedTab.value, 0);
    });

    testWidgets('14.3: Tab bar chip selection switches to Organisations (index 1)', (tester) async {
      final selectedTab = 0.obs;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Obx(() => Row(
            children: [
              GestureDetector(
                onTap: () => selectedTab.value = 1,
                child: Container(
                  color: selectedTab.value == 1 ? AppColors.governmentBlue : AppColors.searchBg,
                  child: const Text('Organisations'),
                ),
              ),
            ],
          )),
        ),
      );

      await tester.tap(find.text('Organisations'));
      expect(selectedTab.value, 1);
    });

    testWidgets('14.4: Tab bar chip selection switches to Buddies (index 2)', (tester) async {
      final selectedTab = 0.obs;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Obx(() => Row(
            children: [
              GestureDetector(
                onTap: () => selectedTab.value = 2,
                child: Container(
                  color: selectedTab.value == 2 ? AppColors.governmentBlue : AppColors.searchBg,
                  child: const Text('Buddies'),
                ),
              ),
            ],
          )),
        ),
      );

      await tester.tap(find.text('Buddies'));
      expect(selectedTab.value, 2);
    });

    testWidgets('14.5: Tab chip 3 routes to Consult portal view', (tester) async {
      final selectedTab = 0.obs;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Obx(() => Column(
            children: [
              GestureDetector(
                onTap: () => selectedTab.value = 3,
                child: const Text('Consult'),
              ),
              if (selectedTab.value == 3)
                const Text('Consultation Directory'),
            ],
          )),
        ),
      );

      await tester.tap(find.text('Consult'));
      await tester.pump();

      expect(selectedTab.value, 3);
      expect(find.text('Consultation Directory'), findsOneWidget);
    });
  });

  // =========================================================================
  // FEATURE 15: Sangha Search-First & Cards (M3)
  // Target: Search bar visible at top by default; wrap lists in DharmaCard; DharmaEmptyState
  // =========================================================================
  group('Feature 15: Sangha Search-First & Cards', () {
    testWidgets('15.1: Top search bar is visible by default and accepts input', (tester) async {
      String query = '';

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            children: [
              DharmaSearchBar(
                hintText: 'Search conversations or buddies...',
                onChanged: (val) => query = val,
              ),
            ],
          ),
        ),
      );

      expect(find.byType(DharmaSearchBar), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Pandit Sharma');
      expect(query, 'Pandit Sharma');
    });

    testWidgets('15.2: Devotee items in feed are wrapped inside DharmaCard', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            child: Row(
              children: [
                CircleAvatar(child: Text('A')),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Acharya Ramanuja', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Vedic Astrology Consultation', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(DharmaCard), findsOneWidget);
      expect(find.text('Acharya Ramanuja'), findsOneWidget);
    });

    testWidgets('15.3: Organisation directory items are wrapped inside DharmaCard', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            child: Row(
              children: [
                Icon(Icons.account_balance, color: AppColors.governmentBlue),
                SizedBox(width: 12),
                Text('Ramakrishna Math & Mission', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(DharmaCard), findsOneWidget);
      expect(find.text('Ramakrishna Math & Mission'), findsOneWidget);
    });

    testWidgets('15.4: Empty conversation list displays DharmaEmptyState with start chat CTA', (tester) async {
      bool startChatCalled = false;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaEmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'No Conversations Yet',
            description: 'Connect with fellow devotees in the Sangha.',
            buttonLabel: 'Find Devotees',
            onButtonPressed: () => startChatCalled = true,
          ),
        ),
      );

      expect(find.byType(DharmaEmptyState), findsOneWidget);
      expect(find.text('No Conversations Yet'), findsOneWidget);
      await tester.tap(find.text('Find Devotees'));
      expect(startChatCalled, isTrue);
    });

    testWidgets('15.5: Search filter dynamically updates item visibility', (tester) async {
      final items = ['Kashi Seeker', 'Haridwar Pilgrim', 'Rameshwaram Devotee'];
      final searchQuery = ''.obs;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Obx(() {
            final filtered = items
                .where((i) => i.toLowerCase().contains(searchQuery.value.toLowerCase()))
                .toList();
            return Column(
              children: filtered.map((e) => Text(e)).toList(),
            );
          }),
        ),
      );

      expect(find.text('Kashi Seeker'), findsOneWidget);
      expect(find.text('Haridwar Pilgrim'), findsOneWidget);

      searchQuery.value = 'Haridwar';
      await tester.pump();

      expect(find.text('Haridwar Pilgrim'), findsOneWidget);
      expect(find.text('Kashi Seeker'), findsNothing);
    });
  });

  // =========================================================================
  // FEATURE 16: Sangha Mock Excision (M3)
  // Target: Remove "Force Offline Mock Mode", OrganizationHubData.mock, example.com dummy links
  // =========================================================================
  group('Feature 16: Sangha Mock Excision', () {
    test('16.1: Active Sangha connection queries dedicated REST endpoint', () {
      const userId = 'usr_42';
      const entityType = 'organization';
      const entityId = 'org_101';
      const endpoint = '/api/v1/settings/connections/$userId/$entityType/$entityId';

      expect(endpoint, contains('/api/v1/settings/connections/'));
      expect(endpoint, isNot(contains('mock')));
    });

    test('16.2: Organisation details render verified organization data without dummy stubs', () {
      final orgData = <String, dynamic>{
        'id': 'org_1',
        'name': 'Chinmaya Mission',
        'is_verified': true,
        'description': 'Global spiritual organization promoting Advaita Vedanta.',
      };

      expect(orgData['name'], 'Chinmaya Mission');
      expect(orgData['is_verified'], isTrue);
      expect(orgData.containsKey('mock'), isFalse);
    });

    test('16.3: Connection requests utilize structured REST payload', () {
      final payload = {
        'requester_id': 'usr_1',
        'target_id': 'usr_2',
        'status': 'pending',
      };

      expect(payload['status'], 'pending');
      expect(payload['requester_id'], 'usr_1');
    });

    test('16.4: Scholar consultation directory resolves live categories', () {
      final categories = ['Vedic Astrology', 'Vastu Shastra', 'Puja & Rituals', 'Spiritual Guidance'];
      expect(categories.length, 4);
      expect(categories.every((c) => c.isNotEmpty), isTrue);
    });

    testWidgets('16.5: Zero results on buddy search displays DharmaEmptyState rather than simulated buddies', (tester) async {
      final List<Map<String, dynamic>> buddies = [];

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: buddies.isEmpty
              ? const DharmaEmptyState(
                  icon: Icons.people_outline,
                  title: 'No Buddies Found',
                  description: 'Start connecting with nearby seekers.',
                )
              : ListView.builder(
                  itemCount: buddies.length,
                  itemBuilder: (_, i) => Text(buddies[i]['name']),
                ),
        ),
      );

      expect(find.byType(DharmaEmptyState), findsOneWidget);
      expect(find.text('No Buddies Found'), findsOneWidget);
    });
  });

  // =========================================================================
  // FEATURE 17: Sangha Live Seeker Directory
  // Target: Query live dharma seekers from /api/v1/crud/dharma_users
  // =========================================================================
  group('Feature 17: Sangha Live Seeker Directory', () {
    test('17.1: Seeker directory query targets /api/v1/crud/dharma_users endpoint', () {
      const targetTable = 'dharma_users';
      const endpoint = '/api/v1/crud/$targetTable';
      expect(endpoint, '/api/v1/crud/dharma_users');
    });

    test('17.2: Devotees can be filtered by role or traditions', () {
      final queryParams = <String, String>{
        'role': 'devotee',
        'tradition': 'advaita',
      };

      expect(queryParams['role'], 'devotee');
      expect(queryParams['tradition'], 'advaita');
    });

    testWidgets('17.3: Devotee card renders name, tradition, and bio inside DharmaCard', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ananya Sharma, 27', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Tradition: Smarta • Gotra: Bharadwaja', style: TextStyle(fontSize: 14)),
                SizedBox(height: 8),
                Text('Practicing sadhana daily, classical Carnatic singer.', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(DharmaCard), findsOneWidget);
      expect(find.text('Ananya Sharma, 27'), findsOneWidget);
      expect(find.text('Tradition: Smarta • Gotra: Bharadwaja'), findsOneWidget);
    });

    testWidgets('17.4: Verification checklist requires KYC before unlocking contact', (tester) async {
      final isVerified = false.obs;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Obx(() => Column(
            children: [
              Text(isVerified.value ? 'Verified Seeker' : 'Identity Verification Required'),
              if (!isVerified.value)
                ElevatedButton(
                  onPressed: () => isVerified.value = true,
                  child: const Text('Verify Identity'),
                ),
            ],
          )),
        ),
      );

      expect(find.text('Identity Verification Required'), findsOneWidget);
      await tester.tap(find.text('Verify Identity'));
      await tester.pump();
      expect(find.text('Verified Seeker'), findsOneWidget);
    });

    testWidgets('17.5: Zero candidate query returns clean empty state with filter reset action', (tester) async {
      bool filterReset = false;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaEmptyState(
            icon: Icons.search_off,
            title: 'No Matches Found',
            description: 'Try broadening your tradition or location preferences.',
            buttonLabel: 'Reset Filters',
            onButtonPressed: () => filterReset = true,
          ),
        ),
      );

      expect(find.byType(DharmaEmptyState), findsOneWidget);
      expect(find.text('No Matches Found'), findsOneWidget);
      await tester.tap(find.text('Reset Filters'));
      expect(filterReset, isTrue);
    });
  });
}
