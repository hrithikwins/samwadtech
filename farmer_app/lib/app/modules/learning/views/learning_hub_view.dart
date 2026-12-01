import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getwidget/getwidget.dart';
import 'package:animations/animations.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/learning_hub_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../data/models/learning/learning_models.dart';
import '../../../data/services/realtime_communication_service.dart';

class LearningHubView extends GetView<LearningHubController> {
  const LearningHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const _UserHeader(),
              const SizedBox(height: 16),
              const _SearchSection(),
              const SizedBox(height: 24),
              const _DailyGoalCard(),
              const SizedBox(height: 24),
              const _ContinueSection(),
              const SizedBox(height: 24),
              const _ChallengesSection(),
              const SizedBox(height: 28),
              const _ExploreSection(),
              const SizedBox(height: 28),
              const _SchoolsRow(),
              const SizedBox(height: 28),
              const _RecentActivity(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── User Header ──

class _UserHeader extends GetView<LearningHubController> {
  const _UserHeader();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final identity = controller.userIdentity.value;
      final xp = identity?.totalXp ?? 0;
      final level = 1 + xp ~/ 1000;
      final name = identity?.currentLevel ?? 'Seeker';
      final completed = identity?.totalLessonsCompleted ?? 0;
      final progressVal = completed > 0 ? ((completed % 10) / 10.0) : 0.0;
      return Row(
        children: [
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Get.find<AuthController>().currentUser.value?.name ?? 'Seeker',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.governmentBlue,
                      fontFamily: 'Outfit'),
                ),
                const SizedBox(height: 2),
                Text(
                  'Level $level · $name · $xp XP',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textTertiary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progressVal,
                          backgroundColor: AppColors.governmentBlue.withOpacity(0.08),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.governmentBlue),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completed lessons completed',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.governmentBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.notifications_none,
                color: AppColors.governmentBlue, size: 22),
          ),
        ],
      );
    });
  }
}

// ── Search ──

class _SearchSection extends StatelessWidget {
  const _SearchSection();

  @override
  Widget build(BuildContext context) {
    return DharmaSearchBar(
      hintText: 'Search glossary...',
      onTap: () => Get.toNamed('/learning/glossary'),
    );
  }
}

// ── Daily Goal Card ──

class _DailyGoalCard extends GetView<LearningHubController> {
  const _DailyGoalCard();

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daily Goal',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.governmentBlue,
                      fontFamily: 'Outfit')),
              Obx(() => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: AppColors.governmentBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(
                        '${controller.goalsCompleted.value}/${controller.totalGoals.value} Done',
                        style: const TextStyle(
                            color: AppColors.governmentBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  )),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() {
            final list = controller.challenges;
            if (list.isEmpty) return const SizedBox(height: 4);
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _ChallengeDots(challenges: list),
            );
          }),
          const Divider(color: Color(0xFFEEEEF6)),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🔥 Keep it up!',
                  style: TextStyle(
                      color: Color(0xFFE85A25),
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
              Text('+50 XP on completion',
                  style:
                      TextStyle(color: AppColors.textTertiary, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChallengeDots extends StatelessWidget {
  final List<Map<String, dynamic>> challenges;
  const _ChallengeDots({required this.challenges});

  @override
  Widget build(BuildContext context) {
    const dotSize = 36.0;
    final n = challenges.length;
    return Row(
      children: List.generate(n * 2 - 1, (index) {
        if (index.isEven) {
          final idx = index ~/ 2;
          final c = challenges[idx];
          final done = c['status'] == 'DONE';
          return Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? const Color(0xFF198754).withOpacity(0.1)
                  : AppColors.governmentBlue.withOpacity(0.08),
              border: done
                  ? Border.all(color: const Color(0xFF198754), width: 2)
                  : null,
            ),
            child: Center(
              child: done
                  ? const Icon(Icons.check, color: Color(0xFF198754), size: 18)
                  : Icon(
                      idx == 0
                          ? Icons.menu_book
                          : idx == 1
                              ? Icons.quiz
                              : Icons.lock,
                      color: AppColors.governmentBlue,
                      size: 18),
            ),
          );
        }
        final idx = index ~/ 2;
        final done = challenges[idx]['status'] == 'DONE';
        return Expanded(
          child: Container(
              height: 2,
              color: done ? AppColors.success : AppColors.blueBorder),
        );
      }),
    );
  }
}

// ── Continue Learning ──

class _ContinueSection extends GetView<LearningHubController> {
  const _ContinueSection();

  @override
  Widget build(BuildContext context) {
    final enrolled = <dynamic>[
      ...controller.sanskritCourses
          .where((c) => c.progress > 0 && c.progress < 1),
      ...controller.videoList
          .where((v) => v.progressFraction > 0 && !v.completed),
    ];
    if (enrolled.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 0),
          child: Text('Continue Learning',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.governmentBlue,
                  fontFamily: 'Outfit')),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: enrolled.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final item = enrolled[i];
              final title = item is SanskritCourse
                  ? item.title
                  : (item as VideoTutorial).title;
              final progress = item is SanskritCourse
                  ? item.progress
                  : (item as VideoTutorial).progressFraction;
              return GFCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(12),
                color: AppColors.white,
                content: InkWell(
                  onTap: () => _navigate(item),
                  child: Container(
                    width: 162,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                            item is SanskritCourse
                                ? Icons.menu_book
                                : Icons.play_circle_outline,
                            color: AppColors.governmentBlue,
                            size: 28),
                        const SizedBox(height: 12),
                        Text(title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.textPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor:
                                AppColors.governmentBlue.withOpacity(0.1),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF198754)),
                            minHeight: 5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('${(progress * 100).toInt()}% completed',
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textTertiary)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _navigate(dynamic item) {
    if (item is SanskritCourse) {
      Get.toNamed('/learning/sanskrit/course/${item.id}');
    } else if (item is VideoTutorial) {
      Get.toNamed('/learning/videos/${item.id}');
    }
  }
}

// ── Today's Challenges ──

class _ChallengesSection extends GetView<LearningHubController> {
  const _ChallengesSection();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.challenges;
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Today's Challenges",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.governmentBlue,
                      fontFamily: 'Outfit')),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE088).withOpacity(0.2),
                  border: Border.all(
                      color: const Color(0xFFFFE088).withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.bolt, color: Color(0xFF735C00), size: 14),
                    SizedBox(width: 2),
                    Text('+500 XP',
                        style: TextStyle(
                            color: Color(0xFF735C00),
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...list.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ChallengeTile(challenge: c),
              )),
        ],
      );
    });
  }
}

class _ChallengeTile extends StatelessWidget {
  final Map<String, dynamic> challenge;
  const _ChallengeTile({required this.challenge});

  @override
  Widget build(BuildContext context) {
    final done = challenge['status'] == 'DONE';
    final locked = challenge['status'] == 'LOCKED';
    return GFCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      color: done ? const Color(0xFFFAFAFA) : Colors.white,
      content: GFListTile(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(12),
        avatar: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? AppColors.success.withOpacity(0.1)
                : (locked
                    ? AppColors.blueLight
                    : AppColors.governmentBlue.withOpacity(0.08)),
          ),
          child: Center(
            child: Icon(
              done ? Icons.check_circle : (locked ? Icons.lock : Icons.stars),
              color: done
                  ? const Color(0xFF198754)
                  : (locked
                      ? const Color(0xFF787582)
                      : AppColors.governmentBlue),
            ),
          ),
        ),
        title: Text(
          challenge['title']?.toString() ?? '',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: done ? const Color(0xFF787582) : AppColors.textPrimary,
            decoration: done ? TextDecoration.lineThrough : null,
          ),
        ),
        subTitle: Text(
          '+${challenge['xp_reward']} XP',
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        icon: done
            ? const GFBadge(
                color: AppColors.governmentBlue,
                textColor: Colors.white,
                shape: GFBadgeShape.pills,
                child: Text('DONE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              )
            : (!locked
                ? SizedBox(
                    width: 70,
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () {
                        final id = challenge['id'];
                        if (id == 'sanskrit_lesson') {
                          Get.toNamed('/learning/sanskrit');
                        } else if (id == 'vedanta_quiz') {
                          Get.toNamed('/learning/quizzes');
                        } else if (id == 'scripture_reading') {
                          Get.toNamed('/learning/scriptures');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.governmentBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.zero,
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        elevation: 0,
                      ),
                      child: const Text('START'),
                    ),
                  )
                : const Icon(Icons.lock_outline, size: 18, color: AppColors.textDisabled)),
      ),
    );
  }
}

// ── Explore (Bento Grid) ──

class _ExploreSection extends GetView<LearningHubController> {
  const _ExploreSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explore',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.governmentBlue,
            fontFamily: 'Outfit',
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final sanskritProgress = '${controller.sanskritCourses.where((c) => c.progress == 1.0).length}/${controller.sanskritCourses.length} courses';
          final scripturesProgress = '${controller.scriptures.length} scriptures';
          final stotramsProgress = '${controller.stotrams.length} stotrams';
          final quizzesProgress = '${controller.quizList.length} quizzes';
          
          final totalCards = controller.flashcardDecks.fold<int>(0, (sum, d) => sum + d.cardCount);
          final flashcardsProgress = '$totalCards cards';
          
          final completedVideos = controller.videoList.where((v) => v.completed).length;
          final videosProgress = '$completedVideos/${controller.videoList.length} videos';

          return Column(
            children: [
              // Row 1 (Sanskrit: 3, Scriptures: 2)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _BentoCard(
                      title: 'Sanskrit',
                      subtitle: sanskritProgress,
                      icon: Icons.translate_rounded,
                      route: '/learning/sanskrit',
                      height: 150,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _BentoCard(
                      title: 'Scriptures',
                      subtitle: scripturesProgress,
                      icon: Icons.menu_book_rounded,
                      route: '/learning/scriptures',
                      height: 150,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Row 2 (Stotrams: 2, Quizzes: 3)
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _BentoCard(
                      title: 'Stotrams',
                      subtitle: stotramsProgress,
                      icon: Icons.music_note_rounded,
                      route: '/learning/stotrams',
                      height: 135,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: _BentoCard(
                      title: 'Quizzes',
                      subtitle: quizzesProgress,
                      icon: Icons.quiz_rounded,
                      route: '/learning/quizzes',
                      height: 135,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Row 3 (Flashcards: 1, Videos: 1)
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: _BentoCard(
                      title: 'Flashcards',
                      subtitle: flashcardsProgress,
                      icon: Icons.style_rounded,
                      route: '/learning/flashcards',
                      height: 125,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: _BentoCard(
                      title: 'Videos',
                      subtitle: videosProgress,
                      icon: Icons.play_circle_fill_rounded,
                      route: '/learning/videos',
                      height: 125,
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ],
    );
  }
}

class _BentoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final double height;

  const _BentoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Faded watermark background icon for strong visual memory/scanning
            Positioned(
              right: -8,
              bottom: -12,
              child: Icon(
                icon,
                color: AppColors.governmentBlue.withOpacity(0.04),
                size: 76,
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Get.toNamed(route),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.governmentBlue.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icon,
                              color: AppColors.governmentBlue,
                              size: 26,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.governmentBlue,
                            size: 14,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.governmentBlue,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Schools ──

class _SchoolsRow extends GetView<LearningHubController> {
  const _SchoolsRow();

  @override
  Widget build(BuildContext context) {
    final schools = controller.schoolList;
    if (schools.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Philosophical Schools',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.governmentBlue,
                    fontFamily: 'Outfit')),
            TextButton(
              onPressed: () => Get.toNamed('/learning/schools'),
              child: const Text('See All',
                  style: TextStyle(
                      color: AppColors.governmentBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: schools.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final s = schools[i];
              return ActionChip(
                label: Text(s.nameEnglish,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.governmentBlue)),
                backgroundColor: AppColors.governmentBlue.withOpacity(0.08),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                onPressed: () => Get.toNamed('/learning/schools/${s.id}'),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Recent Activity ──

class _RecentActivity extends GetView<LearningHubController> {
  const _RecentActivity();

  @override
  Widget build(BuildContext context) {
    final acts = controller.activities;
    if (acts.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text('Recent Activity',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.governmentBlue,
                  fontFamily: 'Outfit')),
        ),
        ...acts.take(5).map((a) {
          final icon = a.type == 'LessonCompleted'
              ? Icons.check_circle
              : a.type == 'QuizAttempt'
                  ? Icons.quiz
                  : a.type == 'CourseStarted'
                      ? Icons.play_arrow
                      : Icons.circle;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(icon, size: 18, color: const Color(0xFF198754)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(a.title,
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textSecondary))),
                Text(_timeAgo(a.timestamp),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textTertiary)),
              ],
            ),
          );
        }),
      ],
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
