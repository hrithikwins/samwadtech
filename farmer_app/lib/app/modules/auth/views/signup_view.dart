import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_pages.dart';
import '../controllers/auth_controller.dart';

class SignupView extends GetView<AuthController> {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Obx(() {
          final step = controller.currentSignupStep.value;
          return Column(
            children: [
              _buildTopBar(step),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                            begin: const Offset(0.06, 0),
                        end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOut,
                            ),
                          ),
                      child: child,
                    ),
                  ),
                  child: _getStepView(step),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildTopBar(int step) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Column(
        children: [
          Row(
            children: [
              if (step > 1)
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  color: AppColors.heritageBrownLight,
                  onPressed: () {
                    if (step > 1) {
                      controller.currentSignupStep.value = step - 1;
                    } else {
                      Get.toNamed(Routes.AUTH_LOGIN);
                    }
                  },
                )
              else
                const SizedBox(width: 48),
              const Spacer(),
              GestureDetector(
                onTap: () => Get.toNamed(Routes.AUTH_LOGIN),
                child: Text(
                  'Sign In',
                  style: GoogleFonts.inter(
                    color: AppColors.heritageBrownLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          const SizedBox(height: 8),
          _buildStepDots(step),
        ],
      ),
    );
  }

  Widget _buildStepDots(int step) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final idx = i + 1;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: idx == step ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: idx <= step ? AppColors.governmentBlue : AppColors.warmWhite,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _getStepView(int step) {
    switch (step) {
      case 1:
        return _buildStepAccount();
      case 2:
        return _buildStepRoleSelection();
      case 3:
        return _buildStepSpiritualProfile();
      default:
        return const SizedBox.shrink();
    }
  }

  // --- Step 1: Account ---
  Widget _buildStepAccount() {
    return SingleChildScrollView(
      key: const ValueKey('step_account'),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Form(
        key: controller.signupFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Text(
              'Create Account',
              style: GoogleFonts.almendra(
                color: AppColors.governmentBlue,
                fontSize: 32,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Begin your sacred journey.',
              style: GoogleFonts.inter(
                color: AppColors.heritageBrownLight,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 40),
            _buildField(
              controller: controller.signupNameController,
              label: 'Full Name',
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: controller.signupEmailController,
              label: 'Email Address',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: controller.signupPhoneController,
              label: 'Phone Number',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: controller.signupPasswordController,
              label: 'Password',
              obscure: true,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: Obx(
                () => ElevatedButton(
                  onPressed:
                      controller.isLoading.value ? null : controller.signup,
                  style: _buttonStyle(),
                  child: Text(
                    controller.isLoading.value
                        ? 'Creating account...'
                        : 'Create Account',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: controller.continueAsGuest,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.governmentBlue,
                  side: const BorderSide(color: AppColors.governmentBlue),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Continue as Guest',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Step 2: Onboarding Carousel ---
  Widget _buildStepOnboarding() {
    final pageController = PageController();
    final RxInt pageIndex = 0.obs;

    final slides = [
      {
        'title': 'Explore Sacred Spaces',
        'desc':
            'Discover ancient temples, check real-time crowd density, and view live ritual streams.',
        'image': 'assets/images/onboarding_sacred.webp',
      },
      {
        'title': 'Sacred Seva & Community',
        'desc':
            'Contribute to temple maintenance, clean sacred ghats, and coordinate global volunteering.',
        'image': 'assets/images/onboarding_seva.webp',
      },
      {
        'title': 'Vedic Gurukul Learning',
        'desc':
            'Connect with traditional scholars, access digitised Shastra libraries, and track daily Sadhana.',
        'image': 'assets/images/onboarding_learning.webp',
      },
      {
        'title': 'Lineage & Alignment',
        'desc':
            'Preserve your family Gotra, document your Guru Parampara, and trace lineage alignments.',
        'image': 'assets/images/onboarding_lineage.webp',
      },
    ];

    return Column(
      key: const ValueKey('step_onboarding'),
      children: [
        Expanded(
          child: PageView.builder(
            controller: pageController,
            onPageChanged: (i) => pageIndex.value = i,
            itemCount: slides.length,
            itemBuilder: (_, i) {
              final slide = slides[i];
              return Container(
                margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: AssetImage(slide['image']!),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.65),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slide['title']!,
                        style: GoogleFonts.almendra(
                          color: AppColors.governmentBlue,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        slide['desc']!,
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            children: [
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(slides.length, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: pageIndex.value == i ? 24 : 8,
                      decoration: BoxDecoration(
                        color:
                            pageIndex.value == i
                                ? AppColors.governmentBlue
                                : AppColors.warmWhite,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    if (pageIndex.value < slides.length - 1) {
                      pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      controller.currentSignupStep.value = 3;
                    }
                  },
                  style: _buttonStyle(),
                  child: Text(
                    pageIndex.value == slides.length - 1
                        ? 'Choose Role'
                        : 'Next',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Step 3: Role Selection ---
  Widget _buildStepRoleSelection() {
    final roles = [
      {
        'id': 'SEEKER',
        'title': 'Universal Seeker',
        'desc': 'Track Sadhana, study sacred scriptures, locate temples.',
        'icon': Icons.explore_outlined,
      },
      {
        'id': 'VOLUNTEER',
        'title': 'Seva Volunteer',
        'desc': 'Participate in temple cleaning, event coordination.',
        'icon': Icons.favorite_border_outlined,
      },
      {
        'id': 'PANDIT',
        'title': 'Vedic Priest',
        'desc': 'Offer ritual bookings, manage temple listings.',
        'icon': Icons.account_balance_outlined,
      },
      {
        'id': 'SCHOLAR',
        'title': 'Spiritual Scholar',
        'desc': 'Contribute translations, review community edits.',
        'icon': Icons.menu_book_outlined,
      },
    ];

    return Container(
      key: const ValueKey('step_role'),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Your Path',
            style: GoogleFonts.almendra(
              color: AppColors.governmentBlue,
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose how you\'d like to engage.',
            style: GoogleFonts.inter(
              color: AppColors.heritageBrownLight,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: roles.length,
              itemBuilder: (_, i) {
                final r = roles[i];
                final roleId = r['id'].toString();
                return Obx(() {
                  final selected =
                      controller.selectedSignupRole.value == roleId;
                  return GestureDetector(
                    onTap: () => controller.selectedSignupRole.value = roleId,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              selected
                                  ? AppColors.governmentBlue
                                  : AppColors.warmWhite,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            r['icon'] as IconData,
                            color:
                                selected
                                    ? AppColors.governmentBlue
                                    : AppColors.heritageBrownLight,
                            size: 26,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r['title'].toString(),
                                  style: GoogleFonts.inter(
                                    fontSize: 17,
                                    color:
                                        selected
                                            ? AppColors.governmentBlue
                                            : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  r['desc'].toString(),
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: AppColors.heritageBrownLight,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.governmentBlue,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () => controller.currentSignupStep.value = 3,
              style: _buttonStyle(),
              child: Text(
                'Next',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // --- Step 4: Spiritual Profile ---
  Widget _buildStepSpiritualProfile() {
    return SingleChildScrollView(
      key: const ValueKey('step_profile'),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Spiritual Profile',
            style: GoogleFonts.almendra(
              color: AppColors.governmentBlue,
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share your lineage details.',
            style: GoogleFonts.inter(
              color: AppColors.heritageBrownLight,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 40),
          _buildField(
            controller: controller.signupGotraController,
            label: 'Gotra (e.g. Kashyapa)',
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: controller.signupSampradayaController,
            label: 'Sampradaya (e.g. Advaita)',
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: controller.signupParamparaController,
            label: 'Parampara / Guru lineage',
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: Obx(
              () => ElevatedButton(
                onPressed:
                    controller.isLoading.value
                        ? null
                        : controller.submitSpiritualProfile,
                style: _buttonStyle(),
                child: Text(
                  controller.isLoading.value
                      ? 'Finalizing...'
                      : 'Complete Profile',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: GoogleFonts.inter(fontSize: 16, color: AppColors.charcoal),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.governmentBlue,
            width: 2,
          ),
        ),
        labelStyle: GoogleFonts.inter(
          color: AppColors.heritageBrownLight,
          fontSize: 14,
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.governmentBlue,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.governmentBlue.withOpacity(0.5),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}
