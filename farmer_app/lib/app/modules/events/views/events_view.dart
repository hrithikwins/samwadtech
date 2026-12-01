import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_empty_state.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../controllers/events_controller.dart';
import 'widgets/events_skeleton.dart';
import 'widgets/festival_card.dart';
import 'widgets/yatra_card.dart';
import 'widgets/satsang_card.dart';
import 'widgets/retreat_card.dart';
import 'widgets/section_header.dart';
import 'widgets/event_registration_card.dart';
import 'widgets/mini_calendar.dart';

class EventsView extends GetView<EventsController> {
  const EventsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const EventsSkeleton();
        }

        if (controller.error.value != null) {
          return _buildErrorState();
        }

        final hasAnyEvents = controller.festivals.isNotEmpty ||
            controller.yatras.isNotEmpty ||
            controller.satsangs.isNotEmpty ||
            controller.retreats.isNotEmpty ||
            controller.myRegistrations.isNotEmpty;

        if (!hasAnyEvents) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: controller.fetchAll,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildSearchHeader()),
              SliverToBoxAdapter(child: _buildSectionLabel()),
              if (controller.viewMode.value == ViewMode.calendar)
                SliverToBoxAdapter(child: _buildCalendar()),
              if (controller.festivals.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSection(
                    sectionKey: 'festivals',
                    title: 'festivals'.tr,
                    icon: Icons.celebration_outlined,
                    child: Column(
                      children: controller.festivals
                          .take(5)
                          .map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: FestivalCard(
                                  event: e,
                                  onNotify: () => controller.attendEvent(e.id),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              if (controller.yatras.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSection(
                    sectionKey: 'yatras',
                    title: 'yatras'.tr,
                    icon: Icons.directions_walk,
                    child: Column(
                      children: controller.yatras
                          .take(5)
                          .map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: YatraCard(
                                  event: e,
                                  onRegister: () => controller.attendEvent(e.id),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              if (controller.satsangs.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSection(
                    sectionKey: 'satsangs',
                    title: 'satsangs'.tr,
                    icon: Icons.group_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSatsangFilterTabs(),
                        ...controller.filteredSatsangs
                            .take(5)
                            .map((e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: SatsangCard(
                                    event: e,
                                    onJoin: () => controller.attendEvent(e.id),
                                  ),
                                ))
                            .toList(),
                      ],
                    ),
                  ),
                ),
              if (controller.retreats.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSection(
                    sectionKey: 'retreats',
                    title: 'retreats'.tr,
                    icon: Icons.nature_people_outlined,
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: controller.retreats.length,
                      itemBuilder: (_, i) => RetreatCard(
                        event: controller.retreats[i],
                        onKnowMore: () => controller.attendEvent(controller.retreats[i].id),
                      ),
                    ),
                  ),
                ),
              if (controller.myRegistrations.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSection(
                    sectionKey: 'myRegistrations',
                    title: 'my_events'.tr,
                    icon: Icons.event_available,
                    child: Column(
                      children: controller.myRegistrations
                          .map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: EventRegistrationCard(
                                  event: e,
                                  status: 'confirmed',
                                  onViewDetails: () => controller.attendEvent(e.id),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSearchHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: DharmaSearchBar(
        hintText: 'search_events'.tr,
        onTap: () => Get.toNamed('/search'),
      ),
    );
  }

  Widget _buildSectionLabel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Row(
        children: [
            Text(
              'sacred_events'.tr,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.governmentBlue,
            ),
          ),
          const Spacer(),
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ToggleButton(
                  icon: Icons.list,
                  isSelected: controller.viewMode.value == ViewMode.list,
                  onTap: () {
                    if (controller.viewMode.value != ViewMode.list) {
                      controller.toggleViewMode();
                    }
                  },
                ),
                _ToggleButton(
                  icon: Icons.calendar_month,
                  isSelected: controller.viewMode.value == ViewMode.calendar,
                  onTap: () {
                    if (controller.viewMode.value != ViewMode.calendar) {
                      controller.toggleViewMode();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: MiniCalendar(
        currentMonth: DateTime.now(),
        datesWithEvents: controller.getDatesWithEvents(DateTime.now()),
        onMonthChanged: (_) {},
        onDaySelected: (_) {},
      ),
    );
  }

  Widget _buildSection({
    required String sectionKey,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final isCollapsed = controller.collapsedSections[sectionKey] ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeader(
            sectionKey: sectionKey,
            title: title,
            icon: icon,
            collapsedSections: controller.collapsedSections,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AnimatedCrossFade(
            firstChild: child,
            secondChild: const SizedBox.shrink(),
            crossFadeState: isCollapsed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ),
      ],
    );
  }

  Widget _buildSatsangFilterTabs() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Obx(() {
        final selected = controller.satsangFilter.value;
        return SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: EventsController.satsangFilters.length,
            itemBuilder: (_, i) {
              final filter = EventsController.satsangFilters[i];
              final isSelected = selected == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => controller.setSatsangFilter(filter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.governmentBlue : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected ? AppColors.governmentBlue : Colors.grey.shade200,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        filter,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildErrorState() {
    return DharmaEmptyState(
      icon: Icons.cloud_off,
      title: 'error'.tr,
      description: controller.error.value ?? '',
      buttonLabel: 'try_again_events'.tr,
      onButtonPressed: controller.fetchAll,
    );
  }

  Widget _buildEmptyState() {
    return DharmaEmptyState(
      icon: Icons.event_busy,
      title: 'no_events_scheduled'.tr,
      description: 'check_back_later_events'.tr,
      buttonLabel: 'refresh'.tr,
      onButtonPressed: controller.fetchAll,
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.governmentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 22,
          color: isSelected ? Colors.white : AppColors.textTertiary,
        ),
      ),
    );
  }
}
