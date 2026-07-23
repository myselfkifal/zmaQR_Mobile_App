import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/payment_profile.dart';
import '../../services/storage_service.dart';
import 'home_view.dart';
import 'universal_qr_view.dart';
import 'contacts_view.dart';
import 'qr_scanner_view.dart';
import 'settings_view.dart';

class DashboardShell extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;

  const DashboardShell({super.key, required this.user, required this.onLogout});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  // Indices: 0=Profiles, 1=Contacts, 2=QR(FAB), 3=Analytics, 4=Settings
  int _currentIndex = 0;
  late List<Widget> _views;
  late AppUser _user;

  void _onAddContactPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerView()),
    );
  }

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _initViews();
  }

  void _initViews() {
    _views = [
      HomeView(user: _user),
      ContactsView(onAddPressed: _onAddContactPressed),
      UniversalQRView(user: _user),
      _AnalyticsView(user: _user),
      SettingsView(
        user: _user,
        onLogout: widget.onLogout,
        onUserUpdated: (updatedUser) {
          setState(() {
            _user = updatedUser;
            _initViews();
          });
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: _views),
      floatingActionButton: _buildCenterFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildCenterFAB() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UniversalQRView(user: _user)),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF8B7CF8), Color(0xFF5A49E3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6C5CE7).withOpacity(0.45),
              blurRadius: 16,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: const Icon(
          Icons.qr_code_2_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: Colors.white,
      elevation: 16,
      shadowColor: Colors.black.withOpacity(0.1),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            // Left side: Profiles, Contacts
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(
                      0, Icons.home_rounded, Icons.home_rounded, 'Home'),
                  _buildNavItem(1, Icons.person_outline_rounded,
                      Icons.person_rounded, 'Contacts'),
                ],
              ),
            ),
            // Center gap for FAB with 'Scan' text underneath
            SizedBox(
              width: 72,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Universal',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6C5CE7),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
            // Right side: Analytics, Settings
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(3, Icons.pie_chart_outline_rounded,
                      Icons.pie_chart_rounded, 'Analytics'),
                  _buildNavItem(4, Icons.settings_outlined,
                      Icons.settings_rounded, 'Settings'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
      int index, IconData outline, IconData solid, String label) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? const Color(0xFF6C5CE7)
        : const Color(0xFF64748B); // Darkened inactive color

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Purple underline indicator at top when selected
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: isSelected ? 24 : 0,
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Icon(
              isSelected ? solid : outline,
              color: color,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Analytics View ──────────────────────────────────────────────────────────
class _AnalyticsView extends StatefulWidget {
  final AppUser user;
  const _AnalyticsView({required this.user});

  @override
  State<_AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<_AnalyticsView> {
  int _total = 0, _banks = 0, _wallets = 0, _microfinance = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profiles = await StorageService.loadProfiles();
    setState(() {
      _total = profiles.length;
      _banks = profiles
          .where((p) => StorageService.getBankById(p.bankId).category == 'bank')
          .length;
      _wallets = profiles.where((p) {
        final cat = StorageService.getBankById(p.bankId).category;
        return cat == 'wallet' || cat == 'raast';
      }).length;
      _microfinance = profiles
          .where((p) =>
              StorageService.getBankById(p.bankId).category == 'microfinance')
          .length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analytics',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
              ),
            ),
            Text(
              'Overview of your payment profiles',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, color: const Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 24),

            // Total profiles hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Profiles',
                      style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('$_total',
                      style: GoogleFonts.spaceGrotesk(
                          color: Colors.white,
                          fontSize: 52,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Payment methods saved',
                      style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withOpacity(0.7), fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stat grid
            Row(
              children: [
                Expanded(
                    child: _statCard('🏦', 'Banks', '$_banks',
                        const Color(0xFF0072FF), const Color(0xFFEEF4FF))),
                const SizedBox(width: 14),
                Expanded(
                    child: _statCard('📱', 'Wallets', '$_wallets',
                        const Color(0xFF00A86B), const Color(0xFFEEFAF4))),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                    child: _statCard('🏘️', 'Microfinance', '$_microfinance',
                        const Color(0xFFF59E0B), const Color(0xFFFFFBEB))),
                const SizedBox(width: 14),
                Expanded(
                    child: _statCard(
                        '⭐',
                        'Default Set',
                        _total > 0 ? 'Yes' : 'No',
                        const Color(0xFF6C5CE7),
                        const Color(0xFFF3F0FF))),
              ],
            ),
            const SizedBox(height: 28),

            Text(
              'QR CODE',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF94A3B8),
                  letterSpacing: 1.2),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.qr_code_2,
                      color: Color(0xFF6C5CE7), size: 44),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Universal QR',
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: const Color(0xFF0F172A))),
                        const SizedBox(height: 4),
                        Text(
                            'Tap the center QR button to view your unified payment QR that contains all $_total profiles at once.',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFF94A3B8),
                                height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
      String emoji, String label, String value, Color accent, Color bg) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 10),
          Text(value,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 28, fontWeight: FontWeight.w900, color: accent)),
          const SizedBox(height: 2),
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF64748B))),
        ],
      ),
    );
  }
}
