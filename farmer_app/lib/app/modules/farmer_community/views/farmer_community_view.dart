import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';

class FarmerCommunityView extends StatelessWidget {
  const FarmerCommunityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text(
          'एफपीओ व कृषक समुदाय',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.paddingHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFpoProfileCard(),
            const SizedBox(height: AppTokens.gapCard),
            _buildCollectiveProcurementCard(),
            const SizedBox(height: AppTokens.gapCard),
            _buildSupportDirectory(),
          ],
        ),
      ),
    );
  }

  Widget _buildFpoProfileCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.12),
                child: const Icon(Icons.groups_rounded, color: AppColors.primaryTeal, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'मालवा किसान प्रोड्यूसर कंपनी लि.',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '840 किसान सदस्य • हातोद संभाग',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          const Text(
            'एफपीओ सक्रिय सेवाएं:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          _buildBulletItem('थोक उर्वरक और बीज खरीद (12% कम दाम पर)'),
          _buildBulletItem('सीधा मंडी ट्रक लोडिंग और डिजिटल वजन'),
          _buildBulletItem('हातोद कस्टम हायरिंग सेंटर उपकरण आरक्षण'),
          const SizedBox(height: 16),
          DharmaButton(
            label: 'एफपीओ सहायता से जुड़ें',
            icon: Icons.phone_in_talk_rounded,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppColors.primaryTeal, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectiveProcurementCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'सामूहिक खरीद मांग',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              Text(
                'सक्रिय',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.success),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warmWhite,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('आईटीसी चौपाल सागर मांग', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    Text('50 क्विंटल शरबती गेहूं ग्रेड-A', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
                Text('₹2,850/क्विंटल', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primaryTeal)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportDirectory() {
    const contacts = [
      {'title': 'कृषि विज्ञान केंद्र (KVK)', 'name': 'डॉ. अरविंद श्रीवास्तव', 'role': 'प्रधान वैज्ञानिक', 'phone': '0731-2527501'},
      {'title': 'एफपीओ प्रबंधक', 'name': 'गोपाल पाटीदार', 'role': 'खरीद प्रमुख', 'phone': '+91-9826011223'},
      {'title': 'नर्मदा वन धन केंद्र', 'name': 'सुरेश टेकाम', 'role': 'वनोपज अधिकारी', 'phone': '+91-7642-251204'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'विशेषज्ञ व सहायता निर्देशिका',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
        ),
        const SizedBox(height: 10),
        ...contacts.map((c) {
          return DharmaCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.support_agent_rounded, color: AppColors.primaryTeal, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c['title']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      Text('${c['name']} • ${c['role']}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.call_rounded, color: AppColors.primaryTeal, size: 20),
                  onPressed: () {},
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
