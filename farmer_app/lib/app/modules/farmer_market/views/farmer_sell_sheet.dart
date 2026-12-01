import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_bottom_sheet.dart';
import '../../../data/services/farmer_api_service.dart';

class FarmerSellSheet extends StatefulWidget {
  final VoidCallback onListingCreated;

  const FarmerSellSheet({super.key, required this.onListingCreated});

  static Future<void> show(BuildContext context, VoidCallback onListingCreated) {
    return DharmaBottomSheet.show(
      context: context,
      title: 'नई उपज या सेवा सूची बनाएं',
      subtitle: 'नया विक्रय प्रस्ताव (60 सेकंड में)',
      child: FarmerSellSheet(onListingCreated: onListingCreated),
    );
  }

  @override
  State<FarmerSellSheet> createState() => _FarmerSellSheetState();
}

class _FarmerSellSheetState extends State<FarmerSellSheet> {
  int currentStep = 1;
  String selectedCrop = 'शरबती गेहूं';
  String variety = 'सी-306 शरबती';
  String grade = 'ग्रेड-A';
  String unit = 'क्विंटल';
  double quantity = 25.0;
  double askingPrice = 2850.0;
  bool isOrganic = true;
  bool isSubmitting = false;

  final crops = [
    {'name': 'शरबती गेहूं', 'variety': 'सी-306', 'unit': 'क्विंटल', 'suggested': 2850.0},
    {'name': 'पीला सोयाबीन', 'variety': 'जेएस 20-34', 'unit': 'क्विंटल', 'suggested': 4620.0},
    {'name': 'देसी चना', 'variety': 'जेजी-11', 'unit': 'क्विंटल', 'suggested': 5850.0},
    {'name': 'जंगली वन शहद', 'variety': 'रॉक बी', 'unit': 'किग्रा', 'suggested': 380.0},
    {'name': 'छाया-शुष्क महुआ', 'variety': 'गोल्डन ग्रेड', 'unit': 'क्विंटल', 'suggested': 3500.0},
  ];

  Future<void> _submitListing() async {
    setState(() => isSubmitting = true);
    final payload = {
      'produceName': selectedCrop,
      'variety': variety,
      'grade': grade,
      'unit': unit,
      'quantity': quantity,
      'isOrganic': isOrganic,
      'askingPrice': askingPrice,
    };

    await FarmerApiService.to.createListing(payload);
    setState(() => isSubmitting = false);

    if (mounted) {
      Navigator.of(context).pop();
      Get.snackbar(
        'सफलतापूर्वक प्रकाशित',
        '$selectedCrop ($quantity $unit) ₹$askingPrice/$unit दर पर मंडी में सूचीबद्ध',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      widget.onListingCreated();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stepper indicator
        Row(
          children: [1, 2, 3].map((step) {
            final isDone = step <= currentStep;
            return Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: isDone ? AppColors.primaryTeal : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        if (currentStep == 1) _buildStep1(),
        if (currentStep == 2) _buildStep2(),
        if (currentStep == 3) _buildStep3(),

        const SizedBox(height: 24),
        Row(
          children: [
            if (currentStep > 1) ...[
              Expanded(
                flex: 1,
                child: DharmaButton(
                  label: 'पिछला',
                  isPrimary: false,
                  onPressed: () => setState(() => currentStep--),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: DharmaButton(
                label: currentStep == 3
                    ? (isSubmitting ? 'प्रकाशित कर रहे हैं...' : 'मंडी में प्रकाशित करें')
                    : 'आगे बढ़ें',
                isLoading: isSubmitting,
                onPressed: () {
                  if (currentStep < 3) {
                    setState(() => currentStep++);
                  } else {
                    _submitListing();
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'चरण 1: आप क्या बेचना चाहते हैं?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        const Text(
          'अपनी पंजीकृत फसल या वनोपज चुनें:',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        ...crops.map((c) {
          final isSelected = c['name'] == selectedCrop;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCrop = c['name'] as String;
                variety = c['variety'] as String;
                unit = c['unit'] as String;
                askingPrice = c['suggested'] as double;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryTeal.withValues(alpha: 0.08) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? AppColors.primaryTeal : AppColors.border,
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                    color: isSelected ? AppColors.primaryTeal : AppColors.textMuted,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c['name'] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? AppColors.primaryTeal : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'किस्म: ${c['variety']} • सुझाई दर: ₹${c['suggested']}/${c['unit']}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'चरण 2: मात्रा और गुणवत्ता दर्ज करें',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'उपलब्ध मात्रा ($unit):',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      if (quantity > 5) setState(() => quantity -= 5);
                    },
                    icon: const Icon(Icons.remove_circle_outline_rounded, size: 32, color: AppColors.primaryTeal),
                  ),
                  Text(
                    '$quantity $unit',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primaryTeal),
                  ),
                  IconButton(
                    onPressed: () => setState(() => quantity += 5),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 32, color: AppColors.primaryTeal),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SwitchListTile(
          value: isOrganic,
          activeColor: AppColors.primaryTeal,
          title: const Text('प्रमाणित जैविक', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: const Text('रासायनिक उर्वरक व कीटनाशक रहित', style: TextStyle(fontSize: 12)),
          onChanged: (val) => setState(() => isOrganic = val),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'चरण 3: मूल्य और मंडी तुलना',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.trending_up_rounded, color: AppColors.success, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'आज का इंदौर मंडी औसत भाव: ₹2,850/क्विंटल',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'सरकारी न्यूनतम समर्थन मूल्य (MSP): ₹2,275/क्विंटल',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'आपकी मांग दर (₹ प्रति $unit):',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixText: '₹ ',
              border: InputBorder.none,
              hintText: askingPrice.toString(),
            ),
            onChanged: (val) {
              final parsed = double.tryParse(val);
              if (parsed != null) askingPrice = parsed;
            },
          ),
        ),
      ],
    );
  }
}
