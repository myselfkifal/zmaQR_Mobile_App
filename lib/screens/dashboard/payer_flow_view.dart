import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/payment_profile.dart';
import '../../services/storage_service.dart';
import '../../widgets/bank_logo.dart';

class PayerFlowView extends StatefulWidget {
  final PaymentProfile profile;

  const PayerFlowView({super.key, required this.profile});

  @override
  State<PayerFlowView> createState() => _PayerFlowViewState();
}

class _PayerFlowViewState extends State<PayerFlowView> {
  String _step = 'select'; // select, view, copy, app, done
  bool _copied = false;

  void _copyDetails() {
    final textToCopy = widget.profile.iban ?? widget.profile.accountNumber;
    Clipboard.setData(ClipboardData(text: textToCopy));
    setState(() {
      _copied = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content:
              Text('✓ Details copied! Open your banking app to paste & pay.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bank = StorageService.getBankById(widget.profile.bankId);
    final color = _parseColor(bank.primaryColor);

    if (_step == 'done') {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDCFCE7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_outline,
                      size: 54, color: Color(0xFF16A34A)),
                ),
                const SizedBox(height: 24),
                Text(
                  'Payment Initiated! ✅',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 8),
                Text(
                  'The payer opened their banking app and completed the transfer to ${widget.profile.accountTitle}.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFF64748B),
                      height: 1.45),
                ),
                const SizedBox(height: 28),
                // Summary box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Payment goes to:'.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF16A34A),
                            letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bank.name,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A)),
                      ),
                      Text(
                        widget.profile.iban ?? widget.profile.accountNumber,
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 13,
                            color: const Color(0xFF475569),
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C5CE7),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      'Finish Simulation',
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'ZmaQR Secure Payer Portal 🇵🇰',
          style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.bold,
              fontSize: 15),
        ),
        shape: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress dots
            Row(
              children: ['select', 'view', 'copy', 'app'].map((s) {
                final idx = ['select', 'view', 'copy', 'app'].indexOf(s);
                final currentIdx =
                    ['select', 'view', 'copy', 'app'].indexOf(_step);
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: currentIdx >= idx
                          ? const Color(0xFF6C5CE7)
                          : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Card view
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.02), blurRadius: 16)
                ],
              ),
              child: _buildStepContent(bank),
            ),
            const SizedBox(height: 20),

            // App Download advertisement banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF312E81).withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.qr_code,
                            color: Color(0xFFFDE68A), size: 16),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ZmaQR Mobile App'.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFDE68A),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Get Paid Instantly with ZmaQR! ⚡',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.25),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tired of copy-pasting numbers or sending screenshots? Download ZmaQR app to generate your own unified payment QR page for free.',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.72),
                        height: 1.45),
                  ),
                  const SizedBox(height: 20),
                  // Mock App stores actions
                  Row(
                    children: [
                      Expanded(
                        child: _buildStoreBadge(
                          badgeLabel: 'GET IT ON',
                          storeName: 'Google Play',
                          icon: Icons.play_arrow,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStoreBadge(
                          badgeLabel: 'Download on the',
                          storeName: 'App Store',
                          icon: Icons.apple,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(BankInfo bank) {
    if (_step == 'select') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Payment Method',
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose your preferred method to proceed.',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, color: const Color(0xFF64748B)),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => setState(() => _step = 'view'),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  BankLogo(bank: bank, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bank.name,
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: const Color(0xFF0F172A)),
                        ),
                        Text(
                          'Tap to view payment details',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 11, color: const Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFFCBD5E1)),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_step == 'view') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Details',
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                _buildRowItem('Bank / Wallet', bank.name),
                const Divider(height: 1),
                _buildRowItem('Account Title', widget.profile.accountTitle),
                const Divider(height: 1),
                _buildRowItem('Account / IBAN',
                    widget.profile.iban ?? widget.profile.accountNumber),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => setState(() => _step = 'copy'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C5CE7),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                'Copy details',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 15),
              ),
            ),
          ),
        ],
      );
    }

    if (_step == 'copy') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Copy & Open Banking App',
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              'Bank: ${bank.name}\nTitle: ${widget.profile.accountTitle}\nAccount: ${widget.profile.iban ?? widget.profile.accountNumber}',
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  height: 1.5,
                  color: const Color(0xFF475569),
                  fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copyDetails,
                  icon: Icon(_copied ? Icons.check : Icons.copy,
                      color: const Color(0xFF6C5CE7), size: 16),
                  label: Text(
                    _copied ? 'Copied!' : 'Copy Details',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF6C5CE7),
                        fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _step = 'app'),
              icon:
                  const Icon(Icons.open_in_new, color: Colors.white, size: 18),
              label: Text(
                'Open ${bank.shortName} App',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C5CE7),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      );
    }

    // step == 'app'
    final color = _parseColor(bank.primaryColor);
    return Column(
      children: [
        BankLogo(bank: bank, size: 72, borderRadius: 20),
        const SizedBox(height: 14),
        Text(
          'Opening ${bank.name}...',
          style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: const Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        Text(
          'The payer will paste your copied details in their official banking application to complete the transfer.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
              fontSize: 12, color: const Color(0xFF64748B), height: 1.45),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: Text(
            '✓ Details copied to clipboard. Ready to paste.',
            style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF047857),
                fontWeight: FontWeight.bold,
                fontSize: 12),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () => setState(() => _step = 'done'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              'User Completes Payment →',
              style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRowItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF94A3B8),
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 1),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreBadge(
      {required String badgeLabel,
      required String storeName,
      required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  badgeLabel,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 6,
                      color: Colors.white.withOpacity(0.6),
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  storeName,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hexStr) {
    try {
      final clean = hexStr.replaceAll('#', '').trim();
      return Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      return Colors.purple;
    }
  }
}
