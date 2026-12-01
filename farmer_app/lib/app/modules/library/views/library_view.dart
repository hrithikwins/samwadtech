import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/library_controller.dart';
import 'digital_archive_view.dart';

class LibraryView extends GetView<LibraryController> {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(
            title: 'sacred_library'.tr,
            trailing: [
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Get.to(() => const DigitalArchiveView()),
                child: const Icon(
                  CupertinoIcons.archivebox,
                  color: AppColors.heritageBrown,
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'SCRIPTURAL WISDOM',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Column(
                    children:
                        controller.books.asMap().entries.map((entry) {
                          final index = entry.key;
                          final book = entry.value;
                          return FadeInEntrance(
                            delay: Duration(milliseconds: 100 * index),
                            child: DharmaCard(
                              margin: const EdgeInsets.only(bottom: 24),
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.warmWhite,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      CupertinoIcons.book,
                                      color: AppColors.templeGold,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          book['title']!,
                                          style: AppTheme.headlineStyle
                                              .copyWith(fontSize: 20),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          book['description']!,
                                          style: AppTheme.bodyStyle.copyWith(
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    CupertinoIcons.chevron_right,
                                    color: AppColors.heritageBrownLight,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
