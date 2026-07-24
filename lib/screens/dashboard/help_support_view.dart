import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Help & Support',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
              ),
            ),
            Text(
              'How can we help you today?',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, color: const Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 24),
            
            // Search / Contact Box
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7CF8), Color(0xFF5A49E3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C5CE7).withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '24/7 Support',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Contact us for any issues with your payment profiles.',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            Text(
              'FREQUENTLY ASKED QUESTIONS',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF94A3B8),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            
            _buildFAQItem(
              'How do I add a new payment profile?',
              'Tap the "+" button on the Home screen and select your bank or wallet. Enter your account details and it will generate a QR code instantly.',
            ),
            const SizedBox(height: 12),
            _buildFAQItem(
              'Is my financial data secure?',
              'Yes! ZmaQR only stores your data locally on your device. We do not transmit or store your payment details on any external servers.',
            ),
            const SizedBox(height: 12),
            _buildFAQItem(
              'How does the Universal QR work?',
              'The Universal QR combines all your saved payment profiles into a single QR code. When someone scans it with the ZmaQR app, they can see all your available payment options.',
            ),
            const SizedBox(height: 12),
            _buildFAQItem(
              'Can I customize my QR colors?',
              'Yes, you can customize the theme colors of your payment profiles in the profile details screen by tapping on the color swatch.',
            ),
            const SizedBox(height: 12),
            _buildFAQItem(
              'What happens if I lose my phone?',
              'Since your data is stored locally, it remains secure on your device. However, you will need to re-add your payment profiles on your new phone as we do not sync data to the cloud for privacy reasons.',
            ),
            const SizedBox(height: 12),
            _buildFAQItem(
              'Can I set a PIN code for the app?',
              'Yes! You can enable a secure PIN code in the Settings tab to ensure only you can access your payment profiles.',
            ),
            const SizedBox(height: 12),
            _buildFAQItem(
              'Are there any fees for using ZmaQR?',
              'No, ZmaQR is a completely free utility app designed to make sharing your payment profiles easier. We do not process transactions or charge any fees.',
            ),
            
            const SizedBox(height: 100), // spacing for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            question,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          iconColor: const Color(0xFF6C5CE7),
          collapsedIconColor: const Color(0xFF94A3B8),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          children: [
            Text(
              answer,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
