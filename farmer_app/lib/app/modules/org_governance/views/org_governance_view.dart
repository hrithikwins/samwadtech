import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/org_governance_controller.dart';

class OrgGovernanceView extends GetView<OrgGovernanceController> {
  const OrgGovernanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'institutional_governance'.tr),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(50),
                    child: CupertinoActivityIndicator(),
                  ),
                );
              }

              final org = controller.orgDetails.value;
              if (org == null) return const Center(child: Text('No Data'));

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeInEntrance(
                      child: DharmaCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GOVERNING BODY',
                              style: AppTheme.goldLabelStyle.copyWith(
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              org['name'],
                              style: AppTheme.headlineStyle.copyWith(
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Trust: ${org['trust']}',
                              style: AppTheme.labelStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(org['history'], style: AppTheme.bodyStyle),
                            const SizedBox(height: 20),
                            _buildInfoRow(
                              CupertinoIcons.doc_plaintext,
                              'Reg No: ${org['regNo']}',
                            ),
                            _buildInfoRow(
                              CupertinoIcons.mail,
                              org['contact'],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    Text(
                      'INSTITUTIONAL MEMBERS',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                    const SizedBox(height: 24),
                    Column(
                      children:
                          controller.members.asMap().entries.map((entry) {
                            final index = entry.key;
                            final member = entry.value;
                            return FadeInEntrance(
                              delay: Duration(milliseconds: 100 * index),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.warmWhite,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: const BoxDecoration(
                                        color: AppColors.warmWhite,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        CupertinoIcons.person,
                                        color: AppColors.heritageBrown,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            member['name'],
                                            style: AppTheme.bodyStyle.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            member['role'],
                                            style: AppTheme.goldLabelStyle
                                                .copyWith(fontSize: 10),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'Joined: ${member['joined']}',
                                      style: AppTheme.dataStyle,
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
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.heritageBrownLight),
          const SizedBox(width: 8),
          Text(label, style: AppTheme.dataStyle),
        ],
      ),
    );
  }
}
