import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/bilingual_text.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../profile/views/profile_view.dart';
import '../../root/controllers/root_controller.dart';
import '../controllers/passport_controller.dart';
import '../../../core/constants/dharma_roles.dart';

class PassportView extends GetView<PassportController> {
  const PassportView({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.cream,
      child: Obx(() {
        if (controller.isLoading.value && controller.sections.isEmpty) {
          return const SkeletonDashboard();
        }

        final completeness = controller.profileCompleteness;

        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                children: [
                  _buildPassportCover(),
                  _buildStatsRow(),
                  _buildMissingFieldsBanner(),
                  _buildStampGrid(),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.horizontalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'stamp_history'.tr.toTitleCase(),
                            style: DharmaTypography.h3(
                              fontSize: 20,
                              color: AppColors.governmentBlue,
                            ),
                          ),
                        ),
                        ...controller.sections.map((section) {
                          final index = controller.sections.indexOf(section);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _PassportSectionCard(
                              section: section,
                              cardIndex: index,
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
            // Confetti Shower Layer (Fires when profile is 100% complete)
            Positioned.fill(
              child: IgnorePointer(
                child: ConfettiShower(start: completeness == 100),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildPassportCover() {
    final name = controller.userName;
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    final streak = controller.sankalpas.isNotEmpty
        ? (controller.sankalpas.first['streak_days']?.toString() ?? '0')
        : '0';

    final effectiveHandle = (user?.username != null && user!.username!.isNotEmpty)
        ? user.username!
        : (user != null && user.name.isNotEmpty
            ? user.name.toLowerCase().replaceAll(' ', '_')
            : 'devotee');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.horizontalPadding,
        MediaQuery.of(Get.context!).padding.top + 20,
        AppSpacing.horizontalPadding,
        32,
      ),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: AppColors.governmentBlue),
                    onPressed: () {
                      try {
                        Get.find<RootController>().openDrawer();
                      } catch (_) {
                        if (Get.context != null) {
                          Scaffold.of(Get.context!).openDrawer();
                        }
                      }
                    },
                  ),
                  const SizedBox(width: 4),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bilingual('धर्म·पासपोर्ट·२०२६', 'DH·PPRT·2026'),
                        style: DharmaTypography.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.templeGold,
                          letterSpacing: 2.5,
                        ),
                      ),
                      Text(
                        'spiritual_passport'.tr.toTitleCase(),
                        style: DharmaTypography.h1(
                          fontSize: 24,
                          color: AppColors.governmentBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Get.to(() => const ProfileView()),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.templeGold.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.templeGold.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    color: AppColors.templeGold,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.blueLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.governmentBlue.withOpacity(0.2), width: 1.5),
                ),
                child: Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'S',
                    style: DharmaTypography.h3(
                      color: AppColors.governmentBlue,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: DharmaTypography.h2(
                        fontSize: 22,
                        color: AppColors.governmentBlue,
                        text: name,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@$effectiveHandle',
                      style: DharmaTypography.bodyStyle(
                        fontSize: 13,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: DharmaRoles.isConsultant(user?.role)
                            ? AppColors.templeGold.withOpacity(0.15)
                            : AppColors.blueLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: DharmaRoles.isConsultant(user?.role)
                              ? AppColors.templeGold.withOpacity(0.4)
                              : AppColors.governmentBlue.withOpacity(0.2),
                        ),
                      ),
                      child: Text(
                        DharmaRoles.passportBadge(user?.role, category: user?.category),
                        style: DharmaTypography.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: DharmaRoles.isConsultant(user?.role)
                              ? AppColors.templeGold
                              : AppColors.governmentBlue,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Dynamic Completeness Ring
              _CompletenessRing(percentage: controller.profileCompleteness),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            height: 1,
            color: AppColors.border.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _coverStat('connections'.tr.toTitleCase(), '${controller.connectionCount.value}'),
              _coverStat('followers'.tr.toTitleCase(), '${controller.followersCount.value}'),
              _coverStat('streak'.tr.toTitleCase(), '$streak ${'days'.tr}'),
              _coverStat('xp'.tr.toTitleCase(), '${user?.reputationXp ?? 0}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _coverStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: DharmaTypography.title(
            fontSize: 16,
            color: AppColors.governmentBlue,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: DharmaTypography.caption(
            fontSize: 11,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.horizontalPadding,
        vertical: 16,
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.governmentBlue.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statItem(Icons.group, '${controller.connectionCount.value}', 'connections'.tr.toTitleCase()),
          _statDivider(),
          _statItem(Icons.chat_bubble_outline, '${controller.messagesCount.value}', 'messages'.tr.toTitleCase()),
          _statDivider(),
          _statItem(Icons.phone_in_talk_outlined, '${controller.callsCount.value}', 'calls'.tr.toTitleCase()),
          _statDivider(),
          _statItem(Icons.business_outlined, '${controller.institutionsCount.value}', 'institutions'.tr.toTitleCase()),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.governmentBlue),
        const SizedBox(height: 4),
        Text(
          value,
          style: DharmaTypography.mono(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: DharmaTypography.caption(
            fontSize: 11,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.border.withOpacity(0.5),
    );
  }

  Widget _buildMissingFieldsBanner() {
    final missing = controller.missingRequiredFields;
    if (missing.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.horizontalPadding, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.libertyGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.libertyGreen.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.libertyGreen, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'profile_complete_title'.tr,
                    style: DharmaTypography.title(
                      fontSize: 18,
                      color: AppColors.libertyGreen,
                    ),
                  ),
                  Text(
                    'profile_complete_desc'.tr,
                    style: DharmaTypography.caption(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.horizontalPadding, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900, size: 24),
              const SizedBox(width: 8),
              Text(
                'complete_your_profile'.tr,
                style: DharmaTypography.title(
                  fontSize: 18,
                  color: Colors.amber.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'missing_fields_desc'.tr,
            style: DharmaTypography.caption(
              fontSize: 13,
              color: Colors.amber.shade800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: missing.map((item) {
              final labelText = bilingual(
                item['label_hi'] ?? item['label'] ?? '',
                item['label'] ?? '',
              );
              return InkWell(
                onTap: () => Get.to(() => const ProfileView()),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_circle_outline, size: 14, color: Colors.amber.shade900),
                      const SizedBox(width: 4),
                      Text(
                        labelText,
                        style: DharmaTypography.caption(
                          fontSize: 12,
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStampGrid() {
    final achievements = controller.achievements;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.horizontalPadding, vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.governmentBlue.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'founding_badges_stamps'.tr.toTitleCase(),
                style: DharmaTypography.h3(
                  fontSize: 20,
                  color: AppColors.governmentBlue,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.templeGold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${achievements.length} ${'badges'.tr}',
                  style: DharmaTypography.mono(
                    color: AppColors.templeGold,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (achievements.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      'no_stamps_yet'.tr,
                      style: DharmaTypography.caption(color: AppColors.textTertiary),
                    ),
                    DharmaSacredTerm.sadhana(
                      layout: DharmaSacredTermLayout.inline,
                      fontSize: 12,
                      primaryColor: AppColors.templeGold,
                    ),
                    Text(
                      'to_unlock_marks'.tr,
                      style: DharmaTypography.caption(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
              ),
              itemCount: achievements.length,
              itemBuilder: (context, index) {
                final ach = achievements[index];
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.templeGold.withOpacity(0.3), width: 1.5),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _iconFromString(ach['icon_name'] ?? 'star'),
                        color: AppColors.templeGold,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ach['title'] ?? '',
                        style: DharmaTypography.title(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.governmentBlue,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ach['description'] ?? '',
                        style: DharmaTypography.caption(
                          fontSize: 10,
                          color: AppColors.heritageBrownLight,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  IconData _iconFromString(String name) {
    switch (name) {
      case 'volunteer_activism_outlined': return Icons.volunteer_activism_outlined;
      case 'flight_takeoff': return Icons.flight_takeoff;
      case 'event': return Icons.event;
      case 'favorite_outline': return Icons.favorite_outline;
      case 'menu_book': return Icons.menu_book;
      case 'check_circle': return Icons.check_circle;
      case 'star': return Icons.star;
      case 'emoji_events': return Icons.emoji_events;
      case 'favorite': return Icons.favorite;
      case 'play_circle_outline': return Icons.play_circle_outline;
      default: return Icons.circle;
    }
  }
}

class _CompletenessRing extends StatelessWidget {
  final int percentage;
  const _CompletenessRing({required this.percentage});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 68,
          height: 68,
          child: CircularProgressIndicator(
            value: percentage / 100,
            strokeWidth: 6,
            backgroundColor: Colors.white.withOpacity(0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.templeGold),
            strokeCap: StrokeCap.round,
          ),
        ),
        Text(
          '$percentage%',
          style: DharmaTypography.mono(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class ConfettiShower extends StatefulWidget {
  final bool start;
  const ConfettiShower({required this.start, super.key});

  @override
  State<ConfettiShower> createState() => _ConfettiShowerState();
}

class _ConfettiShowerState extends State<ConfettiShower> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    if (widget.start) {
      _spawnParticles();
      _controller.forward();
    }
  }

  void _spawnParticles() {
    final random = math.Random();
    _particles.clear();
    for (int i = 0; i < 80; i++) {
      _particles.add(_Particle(
        x: 0.1 + random.nextDouble() * 0.8,
        y: -0.1 - random.nextDouble() * 0.3,
        size: 6 + random.nextDouble() * 8,
        color: [
          AppColors.templeGold,
          AppColors.governmentBlue,
          AppColors.libertyGreen,
          Colors.amber,
          Colors.orange,
          Colors.pink,
        ][random.nextInt(6)],
        speedX: -0.1 + random.nextDouble() * 0.2,
        speedY: 0.15 + random.nextDouble() * 0.3,
        rotationSpeed: -0.2 + random.nextDouble() * 0.4,
      ));
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiShower oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.start && !oldWidget.start) {
      _spawnParticles();
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.start) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ConfettiPainter(_particles, _controller.value),
          child: Container(),
        );
      },
    );
  }
}

class _Particle {
  final double x;
  final double y;
  final double size;
  final Color color;
  final double speedX;
  final double speedY;
  final double rotationSpeed;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.speedX,
    required this.speedY,
    required this.rotationSpeed,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  _ConfettiPainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final curX = (p.x + p.speedX * progress) * size.width;
      final curY = (p.y + p.speedY * progress) * size.height;
      if (curY > size.height || curY < -20) continue;

      final paint = Paint()
        ..color = p.color
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(curX, curY);
      canvas.rotate(progress * p.rotationSpeed * 10);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size / 1.6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _PassportSectionCard extends StatelessWidget {
  final PassportSection section;
  final int cardIndex;

  const _PassportSectionCard({
    required this.section,
    required this.cardIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: section.accentColor.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const Divider(height: 1, color: AppColors.border),
          ...section.entries.map((entry) => _buildEntry(entry)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              section.accentColor,
              section.accentColor.withOpacity(0.85),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(section.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              section.title,
              style: DharmaTypography.title(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${section.entries.length}',
                  style: DharmaTypography.mono(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntry(PassportEntry entry) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (entry.statusColor ?? section.accentColor).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    entry.statusIcon,
                    color: entry.statusColor ?? section.accentColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.label,
                        style: DharmaTypography.bodyStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (entry.subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            entry.subtitle!,
                            style: DharmaTypography.caption(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
              ],
            ),
          ),
          if (section.entries.last != entry)
            Container(
              height: 1,
              margin: const EdgeInsets.only(left: 54),
              color: AppColors.border.withOpacity(0.4),
            ),
        ],
      ),
    );
  }
}
