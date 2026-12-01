import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';

class FarmerPassportView extends StatelessWidget {
  const FarmerPassportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text(
          'संवाद डिजिटल पहचान',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.paddingHorizontal),
        child: Column(
          children: [
            _buildOfficialIdentityCard(),
            const SizedBox(height: AppTokens.gapCard),
            _buildVerifiedCredentialsCard(),
            const SizedBox(height: AppTokens.gapCard),
            _buildOfflineQrCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildOfficialIdentityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'मध्य प्रदेश शासन • डिजिटल किसान पास',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 0.5),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('सत्यापित', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'रामेश पाटीदार',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text(
            'पहचान पत्र: SAMWAD-MP-406-882190',
            style: TextStyle(fontSize: 13, color: Colors.white70, letterSpacing: 1),
          ),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('कुल भूमि', style: TextStyle(fontSize: 10, color: Colors.white60)),
                  SizedBox(height: 2),
                  Text('3.80 एकड़', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('तहसील', style: TextStyle(fontSize: 10, color: Colors.white60)),
                  SizedBox(height: 2),
                  Text('हातोद, इंदौर', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('केसीसी कार्ड', style: TextStyle(fontSize: 10, color: Colors.white60)),
                  SizedBox(height: 2),
                  Text('सत्यापित सक्रिय', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.templeGold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedCredentialsCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'सत्यापित प्रमाणपत्र',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
          ),
          const SizedBox(height: 14),
          _buildCredentialTile('भूलेख खसरा 142/2 डिजिटल सत्यापन', 'म.प्र. भूलेख डिजिटल मुहर • 142/2 हातोद', Icons.verified_user_rounded),
          const Divider(height: 16),
          _buildCredentialTile('मृदा स्वास्थ्य कार्ड', 'केवीके हातोद लैब परीक्षण • pH 7.4', Icons.eco_rounded),
          const Divider(height: 16),
          _buildCredentialTile('मालवा एफपीओ शेयरधारक प्रमाण-पत्र', 'प्रमाणपत्र संख्या #MFPC-2022-0418', Icons.badge_rounded),
        ],
      ),
    );
  }

  Widget _buildCredentialTile(String title, String sub, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryTeal, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
        ),
        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
      ],
    );
  }

  Widget _buildOfflineQrCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(Icons.qr_code_2_rounded, size: 100, color: AppColors.primaryTeal),
          const SizedBox(height: 8),
          const Text(
            'मंडी गेट व खरीद केंद्र त्वरित सत्यापन',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          const Text(
            'मंडी गेट या एफपीओ केंद्र पर त्वरित सत्यापन हेतु यह ऑफलाइन क्यूआर कोड दिखाएं।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          DharmaButton(
            label: 'पहचान पत्र डाउनलोड करें (PDF)',
            isPrimary: false,
            icon: Icons.download_rounded,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
