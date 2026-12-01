import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../routes/app_pages.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Obx(() {
          final status = controller.introStatus.value;
          
          if (status.isEmpty) {
            // Standard multi-step onboarding carousel before requesting introduction
            return Stack(
              children: [
                PageView(
                  controller: controller.pageController,
                  onPageChanged: controller.onPageChanged,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _WelcomePage(controller: controller),
                    _ChoosePathPage(controller: controller),
                    _InterestsPage(controller: controller),
                    _CompleteProfilePage(controller: controller),
                  ],
                ),
                // Floating Top Back Button
                Obx(() {
                  final step = controller.currentPage.value;
                  if (step == 0) return const SizedBox.shrink();
                  return Positioned(
                    top: 12,
                    left: 12,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.heritageBrown),
                      onPressed: controller.previous,
                    ),
                  );
                }),
                // Progress dots indicator
                Obx(() {
                  final step = controller.currentPage.value;
                  if (step == 0) return const SizedBox.shrink();
                  return Positioned(
                    top: 24,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        final isActive = i == step;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive ? AppColors.governmentBlue : AppColors.warmWhite,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ],
            );
          } else if (status == 'pending') {
            return _IntroductionPendingScreen(controller: controller);
          } else if (status == 'verifying' || status == 'accepted') {
            if (controller.isInviterReviewMode.value && controller.currentQuestion.value == null) {
              return _InviterAcceptRequestScreen(controller: controller);
            } else if (controller.isWaitingForOther.value) {
              return _QuestionnaireWaitingScreen(controller: controller);
            } else {
              return _QuestionnaireStepScreen(controller: controller);
            }
          } else if (status == 'approved') {
            return _IntroductionApprovedScreen(controller: controller);
          } else if (status == 'rejected') {
            return _IntroductionRejectedScreen(controller: controller);
          } else {
            return const Center(child: CupertinoActivityIndicator());
          }
        }),
      ),
    );
  }
}

// --- Screen 1: Welcome Page ---
class _WelcomePage extends StatelessWidget {
  final OnboardingController controller;
  const _WelcomePage({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/onboarding_sacred.webp'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.15),
              Colors.black.withOpacity(0.75),
              Colors.black,
            ],
            stops: const [0.0, 0.4, 0.7, 1.0],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: Column(
          children: [
            const Spacer(flex: 3),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
                border: Border.all(color: AppColors.templeGold.withOpacity(0.4), width: 1.5),
              ),
              child: Image.asset(
                'lib/images/logo.webp',
                height: 80,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.blur_on_rounded, size: 80, color: AppColors.templeGold),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'welcome_title'.tr,
              style: DharmaTypography.hero(
                color: AppColors.governmentBlue,
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'welcome_tagline'.tr,
              style: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.85),
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(flex: 2),
            Text(
              'language'.tr.toUpperCase(),
              style: AppTheme.goldLabelStyle.copyWith(fontSize: 11, letterSpacing: 2),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final isEn = controller.selectedLanguage.value == 'en_US';
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LanguageChip(
                    label: 'English',
                    isActive: isEn,
                    onTap: () => controller.selectLanguage('en_US'),
                  ),
                  const SizedBox(width: 16),
                  _LanguageChip(
                    label: 'हिन्दी',
                    isActive: !isEn,
                    onTap: () => controller.selectLanguage('hi_IN'),
                  ),
                ],
              );
            }),
            const SizedBox(height: 48),
            DharmaButton(
              label: 'begin_journey'.tr,
              onPressed: controller.next,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.charcoal,
                elevation: 0,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: const BorderSide(color: AppColors.border),
                ),
              ),
              onPressed: () => controller.signInWithGoogle(fromWelcome: true),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_circle, size: 22, color: AppColors.governmentBlue),
                  const SizedBox(width: 10),
                  Text(
                    'Continue with Google',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Get.toNamed(Routes.AUTH_LOGIN),
              child: Text(
                'Already have an account? Login',
                style: GoogleFonts.inter(
                  color: AppColors.templeGold,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _LanguageChip({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive ? AppColors.templeGold : Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isActive ? AppColors.templeGold : Colors.white.withOpacity(0.75),
            fontSize: 16,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// --- Screen 2: Choose Path Page ---
class _ChoosePathPage extends StatelessWidget {
  final OnboardingController controller;
  const _ChoosePathPage({required this.controller});

  @override
  Widget build(BuildContext context) {
    final paths = [
      {
        'id': 'seeker',
        'label': 'path_explorer_label'.tr,
        'sub': 'path_explorer_sub'.tr,
        'icon': Icons.explore_outlined,
      },
      {
        'id': 'devotee',
        'label': 'path_devotee_label'.tr,
        'sub': 'path_devotee_sub'.tr,
        'icon': Icons.account_balance_outlined,
      },
      {
        'id': 'pilgrim',
        'label': 'path_pilgrim_label'.tr,
        'sub': 'path_pilgrim_sub'.tr,
        'icon': Icons.directions_walk_outlined,
      },
      {
        'id': 'volunteer',
        'label': 'path_volunteer_label'.tr,
        'sub': 'path_volunteer_sub'.tr,
        'icon': Icons.favorite_border_outlined,
      },
      {
        'id': 'student',
        'label': 'path_student_label'.tr,
        'sub': 'path_student_sub'.tr,
        'icon': Icons.menu_book_outlined,
      },
      {
        'id': 'practitioner',
        'label': 'path_practitioner_label'.tr,
        'sub': 'path_practitioner_sub'.tr,
        'icon': Icons.self_improvement_outlined,
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'choose_path_title'.tr,
            style: AppTheme.headlineStyle.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            'choose_path_subtitle'.tr,
            style: AppTheme.bodyStyle.copyWith(
              fontSize: 15,
              color: AppColors.heritageBrownLight,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              itemCount: paths.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (_, i) {
                final item = paths[i];
                final pathId = item['id'] as String;
                return Obx(() {
                  final isSelected = controller.selectedPaths.contains(pathId);
                  return GestureDetector(
                    onTap: () => controller.togglePath(pathId),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.white : AppColors.warmWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.governmentBlue : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.governmentBlue.withOpacity(0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            size: 32,
                            color: isSelected ? AppColors.governmentBlue : AppColors.heritageBrown,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item['label'] as String,
                            textAlign: TextAlign.center,
                            style: DharmaTypography.subtitle(
                              fontSize: 16,
                              color: isSelected ? AppColors.governmentBlue : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['sub'] as String,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: AppColors.heritageBrownLight,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          const SizedBox(height: 16),
          Obx(() => DharmaButton(
                label: 'continue_btn'.tr,
                onPressed: controller.selectedPaths.isNotEmpty ? controller.next : () {},
                isPrimary: controller.selectedPaths.isNotEmpty,
              )),
        ],
      ),
    );
  }
}

// --- Screen 3: Interests Page ---
class _InterestsPage extends StatelessWidget {
  final OnboardingController controller;
  const _InterestsPage({required this.controller});

  @override
  Widget build(BuildContext context) {
    final interests = [
      {'id': 'interest_temples', 'label': 'interest_temples'.tr},
      {'id': 'interest_ashrams', 'label': 'interest_ashrams'.tr},
      {'id': 'interest_gurukuls', 'label': 'interest_gurukuls'.tr},
      {'id': 'interest_pilgrimage', 'label': 'interest_pilgrimage'.tr},
      {'id': 'interest_meditation', 'label': 'interest_meditation'.tr},
      {'id': 'interest_yoga', 'label': 'interest_yoga'.tr},
      {'id': 'interest_japa', 'label': 'interest_japa'.tr},
      {'id': 'interest_kirtan', 'label': 'interest_kirtan'.tr},
      {'id': 'interest_aarti', 'label': 'interest_aarti'.tr},
      {'id': 'interest_gita', 'label': 'interest_gita'.tr},
      {'id': 'interest_vedas', 'label': 'interest_vedas'.tr},
      {'id': 'interest_upanishads', 'label': 'interest_upanishads'.tr},
      {'id': 'interest_sanskrit', 'label': 'interest_sanskrit'.tr},
      {'id': 'interest_philosophy', 'label': 'interest_philosophy'.tr},
      {'id': 'interest_satsang', 'label': 'interest_satsang'.tr},
      {'id': 'interest_study_circles', 'label': 'interest_study_circles'.tr},
      {'id': 'interest_seva', 'label': 'interest_seva'.tr},
      {'id': 'interest_festivals', 'label': 'interest_festivals'.tr},
      {'id': 'interest_ayurveda', 'label': 'interest_ayurveda'.tr},
      {'id': 'interest_astrology', 'label': 'interest_astrology'.tr},
      {'id': 'interest_yatras', 'label': 'interest_yatras'.tr},
      {'id': 'interest_char_dham', 'label': 'interest_char_dham'.tr},
      {'id': 'interest_kumbh', 'label': 'interest_kumbh'.tr},
      {'id': 'interest_temple_runs', 'label': 'interest_temple_runs'.tr},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'interests_title'.tr,
            style: AppTheme.headlineStyle.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            'interests_subtitle'.tr,
            style: AppTheme.bodyStyle.copyWith(
              fontSize: 15,
              color: AppColors.heritageBrownLight,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 10,
                children: interests.map((item) {
                  final id = item['id'] as String;
                  final label = item['label'] as String;
                  return Obx(() {
                    final isSelected = controller.selectedInterests.contains(id);
                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: (_) => controller.toggleInterest(id),
                      selectedColor: AppColors.governmentBlue,
                      backgroundColor: AppColors.warmWhite,
                      labelStyle: GoogleFonts.inter(
                        color: isSelected ? Colors.white : AppColors.charcoal,
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppColors.governmentBlue : AppColors.heritageBrownLight.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      showCheckmark: false,
                    );
                  });
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final valid = controller.selectedInterests.length >= 3;
            return Column(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    '${controller.selectedInterests.length}/3 selected',
                    style: AppTheme.captionStyle.copyWith(
                      color: valid ? AppColors.libertyGreen : AppColors.heritageBrownLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DharmaButton(
                  label: 'continue_btn'.tr,
                  onPressed: valid ? controller.next : () {},
                  isPrimary: valid,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// --- Screen 4: Complete Profile / Introduction Setup Page ---
class _CompleteProfilePage extends StatelessWidget {
  final OnboardingController controller;
  const _CompleteProfilePage({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
      child: SingleChildScrollView(
        child: Obx(() {
          final isGoogleIn = controller.isGoogleSignedIn.value;

          if (!isGoogleIn) {
            // ── State 1: ONLY Sign In with Google (Zero Obstruction) ──
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trusted Introduction',
                  style: AppTheme.headlineStyle.copyWith(fontSize: 30),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in with Google to enter Darshan. Safe, private, and verified access to our sacred community.',
                  style: AppTheme.bodyStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.heritageBrownLight,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 36),
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.templeGold.withOpacity(0.08),
                      border: Border.all(color: AppColors.templeGold.withOpacity(0.3), width: 1.5),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.shield_outlined,
                        size: 48,
                        color: AppColors.templeGold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                _buildBenefitRow(Icons.verified_user_outlined, 'Verified Devotee Network', 'Connect with verified seekers and sacred spaces.'),
                const SizedBox(height: 14),
                _buildBenefitRow(Icons.lock_outline, 'Secure & Private Access', 'Your identity is protected by Google OAuth.'),
                const SizedBox(height: 14),
                _buildBenefitRow(Icons.bolt_outlined, 'Instant Setup', 'Create your handle in one tap and enter.'),
                const SizedBox(height: 40),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.charcoal,
                    elevation: 2,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  onPressed: controller.isLoading.value ? null : controller.signInWithGoogle,
                  child: controller.isLoading.value
                      ? const CupertinoActivityIndicator()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.account_circle, size: 24, color: AppColors.governmentBlue),
                            const SizedBox(width: 12),
                            Text(
                              'Sign In with Google',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Safe & Secure • Instant Community Access',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ],
            );
          }

          // ── State 2: Post-Google Sign In Profile Setup ──
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trusted Introduction',
                style: AppTheme.headlineStyle.copyWith(fontSize: 30),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose your handle and enter who introduced you.',
                style: AppTheme.bodyStyle.copyWith(
                  fontSize: 14,
                  color: AppColors.heritageBrownLight,
                ),
              ),
              const SizedBox(height: 24),

              // Google Profile Badge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.blueSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.blueBorder),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.governmentBlue.withOpacity(0.1),
                      backgroundImage: controller.googlePhotoUrl.value.isNotEmpty
                          ? NetworkImage(controller.googlePhotoUrl.value)
                          : null,
                      child: controller.googlePhotoUrl.value.isEmpty
                          ? const Icon(Icons.person, color: AppColors.governmentBlue)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.googleName.value,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: AppColors.charcoal,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.googleEmail.value,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.success, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Choose Username
              Text(
                'CHOOSE YOUR USERNAME',
                style: AppTheme.goldLabelStyle.copyWith(fontSize: 11, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: controller.usernameController,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (val) => controller.checkUsernameAvailability(val),
                decoration: InputDecoration(
                  hintText: 'e.g. seeker_satsangi',
                  prefixText: '@',
                  filled: true,
                  fillColor: AppColors.warmWhite,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  suffixIcon: controller.isCheckingUsername.value
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CupertinoActivityIndicator(radius: 8),
                        )
                      : (controller.usernameController.text.trim().isNotEmpty
                          ? Icon(
                              controller.isUsernameAvailable.value
                                  ? Icons.check_circle_outline
                                  : Icons.cancel_outlined,
                              color: controller.isUsernameAvailable.value
                                  ? AppColors.success
                                  : AppColors.error,
                              size: 20,
                            )
                          : null),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.governmentBlue, width: 2),
                  ),
                ),
              ),
              if (controller.usernameStatusMessage.value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4),
                  child: Text(
                    controller.usernameStatusMessage.value,
                    style: TextStyle(
                      fontSize: 12,
                      color: controller.isUsernameAvailable.value ? AppColors.success : AppColors.error,
                    ),
                  ),
                ),

              // Username suggestions
              if (controller.usernameSuggestions.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'SUGGESTIONS',
                  style: AppTheme.goldLabelStyle.copyWith(fontSize: 10, letterSpacing: 1.5),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: controller.usernameSuggestions.map((sug) {
                    final isSelected = controller.usernameController.text.trim() == sug;
                    return GestureDetector(
                      onTap: () => controller.selectUsernameSuggestion(sug),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.governmentBlue : AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.governmentBlue : AppColors.border,
                          ),
                        ),
                        child: Text(
                          '@$sug',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 20),

              // Referred / Introduced By Username
              Text(
                'REFERRED BY (OPTIONAL)',
                style: AppTheme.goldLabelStyle.copyWith(fontSize: 11, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: controller.introducedByController,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  hintText: 'e.g. gurubhai_mohan',
                  prefixText: '@',
                  filled: true,
                  fillColor: AppColors.warmWhite,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.governmentBlue, width: 2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  'If a devotee or temple friend introduced you, enter their handle.',
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.textTertiary),
                ),
              ),

              const SizedBox(height: 24),

              // Location Permission Card (Sacred Geography)
              Text(
                'sacred_geography'.tr.toUpperCase(),
                style: AppTheme.goldLabelStyle.copyWith(fontSize: 11, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final granted = controller.locationGranted.value;
                final loading = controller.isLocating.value;
                return DharmaCard(
                  padding: const EdgeInsets.all(20),
                  onTap: granted || loading ? null : controller.requestLocation,
                  color: granted ? AppColors.white : AppColors.warmWhite,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: granted ? AppColors.libertyGreen.withOpacity(0.1) : AppColors.templeGold.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          granted ? Icons.my_location : Icons.location_on_outlined,
                          color: granted ? AppColors.libertyGreen : AppColors.templeGold,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              granted ? 'location_enabled'.tr : 'location_disabled'.tr,
                              style: DharmaTypography.subtitle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'location_perm_title'.tr,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: AppColors.heritageBrownLight,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (loading)
                        const CupertinoActivityIndicator(radius: 10)
                      else if (granted)
                        const Icon(Icons.check_circle, color: AppColors.libertyGreen, size: 22),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 36),

              // Action button
              DharmaButton(
                label: 'Enter Darshan',
                onPressed: controller.completeGoogleRegistration,
                isLoading: controller.isLoading.value,
                showProgressBelow: true,
              ),

              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () async {
                    final uri = Uri.parse('https://dharmakendra.com/privacy-policy');
                    try {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    } catch (_) {}
                  },
                  child: Text(
                    'By continuing, you agree to our Privacy Policy',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.governmentBlue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  static Widget _buildBenefitRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.governmentBlue.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.governmentBlue, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// --- Introduction Pending Screen ---
class _IntroductionPendingScreen extends StatelessWidget {
  final OnboardingController controller;
  const _IntroductionPendingScreen({required this.controller});

  @override
  Widget build(BuildContext context) {
    final inviter = controller.introducedByController.text.isEmpty
        ? (controller.storage.read<String>('intro_inviter_username') ?? 'your inviter')
        : controller.introducedByController.text;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.governmentBlue.withOpacity(0.08),
            ),
            child: const Icon(
              Icons.hourglass_empty_rounded,
              size: 72,
              color: AppColors.governmentBlue,
            ),
          ),
          const SizedBox(height: 48),
          Text(
            'Waiting for @$inviter',
            style: DharmaTypography.h2(
              color: AppColors.governmentBlue,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'to accept your introduction request...\nWe will automatically transition as soon as they accept.',
            style: GoogleFonts.inter(
              color: AppColors.heritageBrown,
              fontSize: 15,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          const CupertinoActivityIndicator(radius: 12),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

// --- Inviter Accept Request Screen ---
class _InviterAcceptRequestScreen extends StatelessWidget {
  final OnboardingController controller;
  const _InviterAcceptRequestScreen({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,
            ),
            child: const Text(
              '🪷',
              style: TextStyle(fontSize: 48),
            ),
          ),
          const SizedBox(height: 36),
          Text(
            'Introduction Request',
            style: DharmaTypography.h1(
              color: AppColors.governmentBlue,
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'A seeker wants to join Dharma Kendra through your introduction. You must complete a 3-step questionnaire to verify your relationship.',
            style: GoogleFonts.inter(
              color: AppColors.heritageBrown,
              fontSize: 15,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          DharmaButton(
            label: 'Accept & Begin',
            onPressed: controller.acceptIntroduction,
            isLoading: controller.isLoading.value,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// --- Questionnaire Step Screen ---
class _QuestionnaireStepScreen extends StatefulWidget {
  final OnboardingController controller;
  const _QuestionnaireStepScreen({required this.controller});

  @override
  State<_QuestionnaireStepScreen> createState() => _QuestionnaireStepScreenState();
}

class _QuestionnaireStepScreenState extends State<_QuestionnaireStepScreen> {
  String? _selectedOptionId;

  @override
  void didUpdateWidget(covariant _QuestionnaireStepScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset selection when question changes
    _selectedOptionId = null;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final question = widget.controller.currentQuestion.value;
      if (question == null) {
        return const Center(child: CupertinoActivityIndicator());
      }

      final title = question['title'] as String? ?? '';
      final options = question['options'] as List? ?? [];
      final step = widget.controller.currentQuestionStep.value;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Progress
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Relationship Confirmation',
                  style: DharmaTypography.title(
                    color: AppColors.heritageBrown,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  '$step / 3',
                  style: DharmaTypography.mono(
                    color: AppColors.governmentBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: step / 3,
              backgroundColor: AppColors.warmWhite,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.governmentBlue),
              borderRadius: BorderRadius.circular(4),
              minHeight: 6,
            ),
            const SizedBox(height: 48),

            // Question Title
            Text(
              title,
              style: DharmaTypography.h2(
                color: AppColors.governmentBlue,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 32),

            // Options List
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (_, index) {
                  final opt = options[index] as Map;
                  final optId = opt['id'] as String;
                  final optLabel = opt['label'] as String;
                  final isSelected = _selectedOptionId == optId;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedOptionId = optId;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.white : AppColors.warmWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.governmentBlue : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.governmentBlue.withOpacity(0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              optLabel,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                color: isSelected ? AppColors.governmentBlue : AppColors.textSecondary,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.governmentBlue,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Submit Button
            DharmaButton(
              label: step == 3 ? 'Submit' : 'Continue',
              onPressed: _selectedOptionId == null
                  ? () {}
                  : () => widget.controller.submitAnswer(question['id'], _selectedOptionId!),
              isPrimary: _selectedOptionId != null,
              isLoading: widget.controller.isLoading.value,
            ),
          ],
        ),
      );
    });
  }
}

// --- Questionnaire Waiting Screen ---
class _QuestionnaireWaitingScreen extends StatelessWidget {
  final OnboardingController controller;
  const _QuestionnaireWaitingScreen({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(),
          const CupertinoActivityIndicator(radius: 20),
          const SizedBox(height: 36),
          Text(
            'Waiting for the other person...',
            style: DharmaTypography.h3(
              color: AppColors.governmentBlue,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'We will automatically proceed to the next question as soon as they submit their answer.',
            style: GoogleFonts.inter(
              color: AppColors.heritageBrown,
              fontSize: 15,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

// --- Introduction Approved Screen ---
class _IntroductionApprovedScreen extends StatelessWidget {
  final OnboardingController controller;
  const _IntroductionApprovedScreen({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: const Text(
              '🪷',
              style: TextStyle(fontSize: 64),
            ),
          ),
          const SizedBox(height: 36),
          Text(
            'Introduction Confirmed',
            style: DharmaTypography.h1(
              color: AppColors.governmentBlue,
              fontSize: 30,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Welcome to Dharma.',
            style: GoogleFonts.inter(
              color: AppColors.heritageBrown,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          DharmaButton(
            label: 'Enter Dharma',
            onPressed: () {
              Get.offAllNamed(Routes.ROOT);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// --- Introduction Rejected Screen ---
class _IntroductionRejectedScreen extends StatelessWidget {
  final OnboardingController controller;
  const _IntroductionRejectedScreen({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.red.withOpacity(0.08),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 36),
          Text(
            'Relationship could not be confirmed.',
            style: DharmaTypography.h2(
              color: Colors.red.shade800,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Please contact the person who introduced you and try again.',
            style: GoogleFonts.inter(
              color: AppColors.heritageBrown,
              fontSize: 15,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          DharmaButton(
            label: 'Start Over',
            onPressed: () {
              // Reset state to start over
              controller.storage.remove('intro_request_id');
              controller.storage.remove('intro_status');
              controller.introStatus.value = '';
              controller.requestId.value = '';
              controller.currentQuestion.value = null;
              controller.isWaitingForOther.value = false;
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PasswordFields extends StatefulWidget {
  final OnboardingController controller;
  const _PasswordFields({required this.controller});

  @override
  State<_PasswordFields> createState() => _PasswordFieldsState();
}

class _PasswordFieldsState extends State<_PasswordFields> {
  int _strength = 0;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  void _updateStrength(String val) {
    setState(() {
      _strength = widget.controller.getPasswordStrength(val);
    });
  }

  @override
  Widget build(BuildContext context) {
    Color strengthColor = Colors.grey;
    String strengthText = 'None';
    if (_strength == 1) {
      strengthColor = Colors.red;
      strengthText = 'Weak';
    } else if (_strength == 2) {
      strengthColor = Colors.orange;
      strengthText = 'Weak';
    } else if (_strength == 3) {
      strengthColor = Colors.amber;
      strengthText = 'Medium';
    } else if (_strength == 4) {
      strengthColor = AppColors.libertyGreen;
      strengthText = 'Strong';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Password Input
        Text(
          'PASSWORD',
          style: AppTheme.goldLabelStyle.copyWith(fontSize: 11, letterSpacing: 2),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller.passwordController,
          obscureText: _obscurePassword,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: _updateStrength,
          decoration: InputDecoration(
            hintText: 'Enter secure password',
            filled: true,
            fillColor: AppColors.warmWhite,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            suffixIcon: IconButton(
              icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.heritageBrownLight),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.governmentBlue, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Password Strength Indicators
        Row(
          children: [
            ...List.generate(4, (index) {
              final active = index < _strength;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: active ? strengthColor : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
            const SizedBox(width: 12),
            Text(
              strengthText,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: strengthColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Confirm Password Input
        Text(
          'CONFIRM PASSWORD',
          style: AppTheme.goldLabelStyle.copyWith(fontSize: 11, letterSpacing: 2),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller.confirmPasswordController,
          obscureText: _obscureConfirm,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            hintText: 'Re-enter password',
            filled: true,
            fillColor: AppColors.warmWhite,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            suffixIcon: IconButton(
              icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.heritageBrownLight),
              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.governmentBlue, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
