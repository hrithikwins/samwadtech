import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/bilingual_text.dart';
import '../../../data/repositories/temple_repository.dart';
import 'institution_preview_sheet.dart';

class ARView extends StatefulWidget {
  final String? modelUrl;

  const ARView({super.key, this.modelUrl});

  @override
  State<ARView> createState() => _ARViewState();
}

class _ARViewState extends State<ARView> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  final TempleRepository _templeRepo = TempleRepository();
  List<Map<String, dynamic>> _sacredShrines = [];
  bool _isLoading = true;
  int _selectedShrineIndex = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _fetchSacredShrines();
  }

  Future<void> _fetchSacredShrines() async {
    try {
      final temples = await _templeRepo.getAllTemples();
      if (mounted) {
        setState(() {
          _sacredShrines = temples.take(10).toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F141C),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DharmaSacredTerm.darshana(
              layout: DharmaSacredTermLayout.chip,
              fontSize: 13,
              primaryColor: AppColors.cream,
              secondaryColor: AppColors.cream.withOpacity(0.85),
            ),
            const SizedBox(width: 8),
            Text(
              'experience'.tr.toTitleCase(),
              style: DharmaTypography.h2(
                color: AppColors.cream,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                text: 'experience'.tr,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F141C),
        elevation: 0,
        foregroundColor: AppColors.cream,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.templeGold))
          : Column(
              children: [
                // 3D Sacred Space Visualizer Canvas
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Starfield / Sacred Mandalas rotating background
                      AnimatedBuilder(
                        animation: _animController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _animController.value * 2 * math.pi,
                            child: Container(
                              width: 300,
                              height: 300,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.templeGold.withOpacity(0.18),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 220,
                                  height: 220,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.libertyGreen.withOpacity(0.12),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Holographic AR Focal Point
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.templeGold.withOpacity(0.35),
                                  AppColors.templeGold.withOpacity(0.0),
                                ],
                              ),
                              border: Border.all(
                                color: AppColors.templeGold.withOpacity(0.6),
                                width: 2,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.temple_hindu,
                                size: 54,
                                color: AppColors.templeGold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.templeGold.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.templeGold.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lens, size: 8, color: Color(0xFF198754)),
                                const SizedBox(width: 6),
                                Text(
                                  'Spatial',
                                  style: DharmaTypography.small(
                                    color: AppColors.cream,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                DharmaSacredTerm.darshana(
                                  layout: DharmaSacredTermLayout.chip,
                                  fontSize: 11,
                                  primaryColor: AppColors.cream,
                                  secondaryColor: AppColors.cream.withOpacity(0.85),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Active',
                                  style: DharmaTypography.small(
                                    color: AppColors.cream,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Top Guidance Banner
                      Positioned(
                        top: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Align device toward sacred horizon to detect consecrated shrines',
                            style: DharmaTypography.bodyStyle(
                              color: AppColors.cream.withOpacity(0.85),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Sacred Shrines Drawer / Carousel from Real DB
                if (_sacredShrines.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF18202C),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      border: Border(
                        top: BorderSide(color: AppColors.templeGold.withOpacity(0.25)),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${'sacred_consecrations'.tr.toTitleCase()} (${_sacredShrines.length})',
                                style: DharmaTypography.h3(
                                  color: AppColors.cream,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  text: 'sacred_consecrations'.tr,
                                ),
                              ),
                              Text(
                                '${_selectedShrineIndex + 1} ${'of'.tr} ${_sacredShrines.length}',
                                style: DharmaTypography.mono(
                                  color: AppColors.templeGold,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 145,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _sacredShrines.length,
                            itemBuilder: (context, idx) {
                              final item = _sacredShrines[idx];
                              final isSelected = idx == _selectedShrineIndex;
                              final name = item['name'] ?? 'Temple';
                              final city = item['city'] ?? item['state'] ?? 'India';
                              final deity = item['deity'] ?? 'Sacred Deity';

                              return GestureDetector(
                                onTap: () {
                                  setState(() => _selectedShrineIndex = idx);
                                },
                                child: Container(
                                  width: 220,
                                  margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.governmentBlue : const Color(0xFF222C3D),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected ? AppColors.templeGold : Colors.white12,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name.toString().toTitleCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DharmaTypography.bodyStyle(
                                          color: AppColors.cream,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          text: name.toString(),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        deity.toString().toTitleCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DharmaTypography.bodyStyle(
                                          color: AppColors.templeGold,
                                          fontSize: 12,
                                          text: deity.toString(),
                                        ),
                                      ),
                                      const Spacer(),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            city.toString().toTitleCase(),
                                            style: DharmaTypography.caption(
                                              color: Colors.white60,
                                              fontSize: 11,
                                              text: city.toString(),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              InstitutionPreviewSheet.show(
                                                item,
                                                templeUid: item['uid'] ?? item['id'] ?? '',
                                              );
                                            },
                                            child: const Icon(
                                              Icons.info_outline,
                                              size: 18,
                                              color: AppColors.templeGold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
