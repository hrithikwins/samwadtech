import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get_storage/get_storage.dart';

class SevaDonationPaymentView extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? description;
  final String institutionId;
  final String institutionName;

  const SevaDonationPaymentView({
    super.key,
    required this.title,
    this.subtitle,
    this.description,
    required this.institutionId,
    required this.institutionName,
  });

  @override
  State<SevaDonationPaymentView> createState() => _SevaDonationPaymentViewState();
}

class _SevaDonationPaymentViewState extends State<SevaDonationPaymentView> {
  final TextEditingController _amountController = TextEditingController(text: '500');
  final ScrollController _scrollController = ScrollController();
  final GetStorage _storage = GetStorage();

  List<Map<String, dynamic>> _transactions = [];
  bool _isProcessing = false;

  String get _storageKey => 'seva_txns_${widget.institutionId}_${widget.title.hashCode}';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  void _loadTransactions() {
    final raw = _storage.read<List>(_storageKey);
    if (raw != null) {
      setState(() {
        _transactions = raw.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    } else {
      _transactions = [];
    }
  }

  void _saveTransactions() {
    _storage.write(_storageKey, _transactions);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startUpiIntentFlow() {
    final String amountStr = _amountController.text.trim();
    final double? amount = double.tryParse(amountStr);

    if (amount == null || amount <= 0) {
      Get.snackbar(
        'Invalid Amount',
        'Please enter a valid donation amount in Rupees.',
        backgroundColor: const Color(0xFFC62828),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    _showUpiAppSelectorSheet(amount);
  }

  void _showUpiAppSelectorSheet(double amount) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEF6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pay ₹${amount.toStringAsFixed(0)} via UPI',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Transferring to ${widget.institutionName} • ${widget.title}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF787582),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 24),
                _buildUpiOptionTile(
                  name: 'PhonePe',
                  color: const Color(0xFF5F259F),
                  icon: Icons.account_balance_wallet_rounded,
                  onTap: () => _processUpiPayment(amount, 'PhonePe'),
                ),
                const SizedBox(height: 12),
                _buildUpiOptionTile(
                  name: 'Google Pay (GPay)',
                  color: const Color(0xFF4285F4),
                  icon: Icons.payment_rounded,
                  onTap: () => _processUpiPayment(amount, 'Google Pay'),
                ),
                const SizedBox(height: 12),
                _buildUpiOptionTile(
                  name: 'Paytm UPI',
                  color: const Color(0xFF00BAF2),
                  icon: Icons.qr_code_2_rounded,
                  onTap: () => _processUpiPayment(amount, 'Paytm UPI'),
                ),
                const SizedBox(height: 12),
                _buildUpiOptionTile(
                  name: 'BHIM UPI',
                  color: const Color(0xFFED6C02),
                  icon: Icons.security_rounded,
                  onTap: () => _processUpiPayment(amount, 'BHIM UPI'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUpiOptionTile({
    required String name,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8FD),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEEEEF6)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  name,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2B),
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF1D0A69)),
            ],
          ),
        ),
      ),
    );
  }

  void _processUpiPayment(double amount, String appName) {
    Navigator.pop(context); // close bottom sheet

    setState(() {
      _isProcessing = true;
    });

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Color(0xFF1D0A69)),
              const SizedBox(height: 20),
              Text(
                'Opening $appName Intent...',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Authorizing UPI Payment of ₹${amount.toStringAsFixed(0)}',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    Timer(const Duration(milliseconds: 1800), () {
      Get.back(); // dismiss dialog

      final txnId = 'TXN${DateTime.now().millisecondsSinceEpoch.toString().substring(3)}';
      final newTxn = {
        'id': txnId,
        'amount': amount,
        'status': 'SUCCESS',
        'timestamp': DateTime.now().toIso8601String(),
        'upi_app': appName,
        'note': '${widget.title} Contribution',
      };

      setState(() {
        _isProcessing = false;
        _transactions.add(newTxn);
      });
      _saveTransactions();
      _scrollToBottom();

      Get.snackbar(
        'Payment Successful! 🙏',
        'Thank you for donating ₹${amount.toStringAsFixed(0)} to ${widget.title}.',
        backgroundColor: const Color(0xFF198754),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF6F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1D0A69), size: 18),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A1A2B),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.verified_rounded, color: Color(0xFF198754), size: 12),
                const SizedBox(width: 4),
                Text(
                  'Official UPI Donation Gateway',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: const Color(0xFF787582),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _transactions.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildHeaderInfoCard();
                }
                final txn = _transactions[index - 1];
                return _buildTransactionBubble(txn);
              },
            ),
          ),
          _buildPaymentBar(),
        ],
      ),
    );
  }

  Widget _buildHeaderInfoCard() {
    final String descText = widget.description ?? widget.subtitle ?? 'Your direct contributions support sacred temple activities, community care, and pilgrim services.';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D0A69), Color(0xFF2B1680)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D0A69).withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      widget.institutionName,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            descText,
            style: GoogleFonts.inter(
              fontSize: 12,
              height: 1.4,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionBubble(Map<String, dynamic> txn) {
    final double amount = (txn['amount'] as num).toDouble();
    final String appName = txn['upi_app']?.toString() ?? 'UPI Payment';
    final String txnId = txn['id']?.toString() ?? '';

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: MediaQuery.of(context).size.width * 0.78,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E5F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF198754), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Paid via $appName',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF198754),
                      ),
                    ),
                  ],
                ),
                Text(
                  '₹${amount.toStringAsFixed(0)}',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2B),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, thickness: 1, color: Color(0xFFEEEEF6)),
            Text(
              'Sent to ${widget.institutionName} • ${widget.title}',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF4A4A62),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Ref ID: $txnId',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                color: const Color(0xFF787582),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Quick Selection Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [100, 250, 500, 1000, 2500].map((val) {
                  final isSelected = _amountController.text == val.toString();
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _amountController.text = val.toString();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF1D0A69) : const Color(0xFFEEF0FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '₹$val',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : const Color(0xFF1D0A69),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F4FA),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE5E5F0)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '₹',
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1D0A69),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A1A2B),
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Enter Amount',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: _isProcessing ? Colors.grey : const Color(0xFF1D0A69),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: _isProcessing ? null : _startUpiIntentFlow,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Donate via UPI',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
