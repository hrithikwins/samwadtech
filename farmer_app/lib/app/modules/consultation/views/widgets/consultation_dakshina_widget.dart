import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dharma_button.dart';

class ConsultationDakshinaWidget extends StatelessWidget {
  final String? upiId;

  const ConsultationDakshinaWidget({super.key, this.upiId});

  Future<void> _launchUpi(BuildContext context) async {
    final Uri url =
        Uri.parse('upi://pay?pa=${upiId ?? 'test@upi'}&pn=Consultant');
    try {
      final bool launched =
          await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content:
                    Text('Could not find a UPI app installed on your device.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to launch UPI.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.templeGold.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.templeGold.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.volunteer_activism, color: AppColors.templeGold),
              const SizedBox(width: 8),
              Text('Offer Dakshina',
                  style: AppTheme.headlineStyle
                      .copyWith(fontSize: 16, color: AppColors.heritageBrown)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '100% of your amount goes directly to the consultant.\n\nPay only if you trust them.\n\nDharma Kendra does not collect, process, verify, or hold any payment. All transactions occur directly between the pilgrim and the consultant.',
            style: AppTheme.labelStyle
                .copyWith(color: AppColors.textSecondary, fontSize: 11),
            textAlign: TextAlign.justify,
          ),
          const SizedBox(height: 16),
          DharmaButton(
            label: 'Offer Dakshina via UPI',
            onPressed: () => _launchUpi(context),
            isPrimary: false,
          ),
        ],
      ),
    );
  }
}
