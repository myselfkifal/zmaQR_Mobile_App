import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../models/app_user.dart';
import '../../models/payment_profile.dart';
import '../../services/storage_service.dart';
import '../../services/pwa_service.dart';
import '../../widgets/bank_logo.dart';
import 'add_profile_view.dart';
import 'profile_detail_view.dart';
import 'qr_scanner_view.dart';

class HomeView extends StatefulWidget {
  final AppUser user;

  const HomeView({super.key, required this.user});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<PaymentProfile> _profiles = [];
  String _searchQuery = '';
  String _categoryFilter = 'all'; // all, bank, wallet
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    _loadData();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _loadData() async {
    final list = await StorageService.loadProfiles();
    if (mounted) {
      setState(() {
        _profiles = list;
      });
    }
  }

  Future<void> _shareQR(String payload, String bankName) async {
    try {
      final qrPainter = QrPainter(
        data: payload,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.Q,
        color: const Color(0xFF0F172A),
        emptyColor: Colors.white,
      );

      final double width = 800;
      final double height = 1000;
      final pictureRecorder = ui.PictureRecorder();
      final canvas = Canvas(pictureRecorder);
      
      // Draw background
      final bgPaint = Paint()..color = const Color(0xFFF8FAFC);
      canvas.drawRect(Rect.fromLTWH(0, 0, width, height), bgPaint);

      // Draw top gradient banner
      final bannerPaint = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 0),
          Offset(width, 200),
          [const Color(0xFF4F46E5), const Color(0xFF3730A3)],
        );
      canvas.drawRect(Rect.fromLTWH(0, 0, width, 250), bannerPaint);

      // Draw text on banner
      final titlePainter = TextPainter(
        text: TextSpan(
          text: "${widget.user.name}'s ZmaQR",
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      titlePainter.layout(maxWidth: width - 80);
      titlePainter.paint(canvas, Offset((width - titlePainter.width) / 2, 60));

      final subTitlePainter = TextPainter(
        text: TextSpan(
          text: widget.user.handle,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white.withAlpha(200),
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      subTitlePainter.layout(maxWidth: width - 80);
      subTitlePainter.paint(canvas, Offset((width - subTitlePainter.width) / 2, 130));

      // Draw white card for QR
      final cardPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(100, 280, 600, 520), const Radius.circular(32)),
        cardPaint,
      );

      // Draw QR Code
      canvas.translate(150, 310);
      qrPainter.paint(canvas, const Size(500, 500));
      canvas.translate(-150, -310);

      // Draw Ad text at the bottom
      final adPainter = TextPainter(
        text: const TextSpan(
          text: 'Get ZmaQR app today to manage all your\nbank accounts & digital wallets in one place!',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6C5CE7),
            height: 1.4,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      adPainter.layout(maxWidth: width - 80);
      adPainter.paint(canvas, Offset((width - adPainter.width) / 2, 850));

      final picture = pictureRecorder.endRecording();
      final img = await picture.toImage(width.toInt(), height.toInt());
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

      if (byteData != null) {
        final buffer = byteData.buffer.asUint8List();
        final xFile = XFile.fromData(buffer,
            mimeType: 'image/png', name: 'zmaqr_$bankName.png');
        await Share.shareXFiles(
          [xFile],
          text: 'Here is my ZmaQR code for $bankName! Download the ZmaQR app today to scan and pay instantly.',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share QR: $e')),
        );
      }
    }
  }

  List<PaymentProfile> get _filteredProfiles {
    return _profiles.where((p) {
      final bank = StorageService.getBankById(p.bankId);
      final matchesSearch =
          p.nickname.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              bank.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.accountTitle.toLowerCase().contains(_searchQuery.toLowerCase());

      if (!matchesSearch) return false;

      if (_categoryFilter == 'bank') return bank.category == 'bank';
      if (_categoryFilter == 'wallet')
        return bank.category == 'wallet' || bank.category == 'raast';

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasDefault = _profiles.isNotEmpty;
    final defaultProfile = hasDefault
        ? _profiles.firstWhere((p) => p.isDefault,
            orElse: () => _profiles.first)
        : null;

    final totalCount = _profiles.length;
    final bankCount = _profiles
        .where((p) => StorageService.getBankById(p.bankId).category == 'bank')
        .length;
    final walletCount = _profiles
        .where((p) =>
            StorageService.getBankById(p.bankId).category == 'wallet' ||
            StorageService.getBankById(p.bankId).category == 'raast')
        .length;

    return SafeArea(
      child: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              _loadData();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User profile header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 23,
                            backgroundColor: const Color(0xFF6C5CE7),
                            backgroundImage: widget.user.avatarBase64 != null
                                ? MemoryImage(
                                    base64Decode(widget.user.avatarBase64!))
                                : null,
                            child: widget.user.avatarBase64 == null
                                ? Text(
                                    widget.user.name
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: GoogleFonts.plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.user.name,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0F172A)),
                              ),
                              Text(
                                widget.user.handle,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFF6C5CE7),
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (kIsWeb) ...[
                            IconButton(
                              onPressed: () {
                                if (isPwaInstallable) {
                                  promptPwaInstall();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('App is already installed or not supported on this browser.')),
                                  );
                                }
                              },
                              icon: const Icon(Icons.download, color: Color(0xFF6C5CE7)),
                              tooltip: 'Install App',
                            ),
                            const SizedBox(width: 4),
                          ],
                          ElevatedButton.icon(
                            onPressed: () async {
                              final beforeCount = _profiles.length;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const AddProfileView()),
                              );
                              _loadData();
                              final afterList =
                                  await StorageService.loadProfiles();
                              if (afterList.length > beforeCount) {
                                _confettiController.play();
                              }
                            },
                            icon: const Icon(Icons.add,
                                size: 16, color: Colors.white),
                            label: Text(
                              'Add',
                              style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6C5CE7),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Default Hero Card
                  if (hasDefault && defaultProfile != null) ...[
                    _buildDefaultHeroCard(defaultProfile),
                    const SizedBox(height: 32),
                  ],

                  // Quick Actions
                  if (hasDefault && defaultProfile != null) ...[
                    Builder(builder: (context) {
                      final defaultBank =
                          StorageService.getBankById(defaultProfile.bankId);
                      final hexStr =
                          defaultBank.primaryColor.replaceAll('#', '').trim();
                      Color dynamicColor;
                      try {
                        dynamicColor = Color(int.parse('FF$hexStr', radix: 16));
                      } catch (_) {
                        dynamicColor = const Color(0xFF00835D);
                      }
                      if (defaultProfile.customTheme != null &&
                          defaultProfile.customTheme!.isNotEmpty) {
                        final themeHex = defaultProfile.customTheme!
                            .split(',')
                            .first
                            .replaceAll('#', '')
                            .trim();
                        try {
                          dynamicColor =
                              Color(int.parse('FF$themeHex', radix: 16));
                        } catch (_) {}
                      }
                      return Row(
                        children: [
                          _buildQuickActionCard(
                              'Share QR',
                              'Share your QR code',
                              Icons.ios_share_rounded,
                              dynamicColor,
                              () async {
                                final user = await StorageService.loadUser();
                                final payload = StorageService.generateSinglePayload(user!, defaultProfile);
                                final bank = StorageService.getBankById(defaultProfile.bankId);
                                _shareQR(payload, bank.name);
                              }),
                          const SizedBox(width: 12),
                          _buildQuickActionCard(
                              'Download QR',
                              'Save to gallery',
                              Icons.download_rounded,
                              dynamicColor,
                              () async {
                                final user = await StorageService.loadUser();
                                final payload = StorageService.generateSinglePayload(user!, defaultProfile);
                                final bank = StorageService.getBankById(defaultProfile.bankId);
                                _shareQR(payload, bank.name);
                              }),
                        ],
                      );
                    }),
                    const SizedBox(height: 20),
                  ],

                  // Statistics grid
                  Row(
                    children: [
                      _buildStatCard(
                          'Total Methods',
                          '$totalCount',
                          Icons.account_balance_wallet_outlined,
                          const Color(0xFF6C5CE7),
                          const Color(0xFFEEF2FF)),
                      const SizedBox(width: 10),
                      _buildStatCard(
                          'Banks',
                          '$bankCount',
                          Icons.account_balance_outlined,
                          const Color(0xFF00835D),
                          const Color(0xFFDCFCE7)),
                      const SizedBox(width: 10),
                      _buildStatCard(
                          'E-Wallets',
                          '$walletCount',
                          Icons.wallet_rounded,
                          const Color(0xFFF59E0B),
                          const Color(0xFFFEF3C7)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Search Bar
                  SizedBox(
                    height: 52,
                    child: TextField(
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 15, color: const Color(0xFF0F172A)),
                      cursorColor: const Color(0xFF6C5CE7),
                      textAlignVertical: TextAlignVertical.center,
                      decoration: InputDecoration(
                        hintText: 'Search profiles...',
                        hintStyle: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF94A3B8)),
                        prefixIcon: const Icon(Icons.search,
                            color: Color(0xFF94A3B8), size: 20),
                        suffixIcon: const Icon(Icons.filter_list_rounded,
                            color: Color(0xFF94A3B8), size: 20),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0), width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                              color: Color(0xFF6C5CE7), width: 1.5),
                        ),
                        hoverColor: Colors.transparent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Filter pills
                  Row(
                    children: [
                      _buildFilterPill('all', 'All', null),
                      const SizedBox(width: 8),
                      _buildFilterPill(
                          'bank', 'Banks', Icons.account_balance_outlined),
                      const SizedBox(width: 8),
                      _buildFilterPill(
                          'wallet', 'E-Wallets', Icons.wallet_rounded),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Profiles list cards
                  if (_filteredProfiles.isEmpty) ...[
                    _buildEmptyState(),
                  ] else ...[
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _filteredProfiles.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final p = _filteredProfiles[index];
                        final bank = StorageService.getBankById(p.bankId);

                        return TweenAnimationBuilder<double>(
                          duration: Duration(milliseconds: 300 + (index * 80)),
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, 30 * (1.0 - value)),
                              child: Opacity(
                                opacity: value,
                                child: child,
                              ),
                            );
                          },
                          child: GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProfileDetailView(
                                    profile: p,
                                    onProfilesChanged: _loadData,
                                  ),
                                ),
                              );
                              _loadData();
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Row(
                                children: [
                                  Container(
                                    width: 5,
                                    height: 72,
                                    color: p.customTheme != null &&
                                            p.customTheme!.isNotEmpty
                                        ? _parseColor(
                                            p.customTheme!.split(',')[0])
                                        : _parseColor(bank.primaryColor),
                                  ),
                                  const SizedBox(width: 14),
                                  BankLogo(bank: bank, size: 42),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              p.nickname,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                      color: const Color(
                                                          0xFF0F172A)),
                                            ),
                                            if (p.isDefault) ...[
                                              const SizedBox(width: 6),
                                              const Icon(Icons.star,
                                                  color: Color(0xFFF59E0B),
                                                  size: 14),
                                            ]
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          p.accountTitle.toUpperCase(),
                                          style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                              color: const Color(0xFF475569)),
                                        ),
                                        Text(
                                          p.iban ?? p.accountNumber,
                                          style: GoogleFonts.spaceGrotesk(
                                              fontSize: 11,
                                              color: const Color(0xFF94A3B8),
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(right: 14),
                                    child: Icon(Icons.chevron_right,
                                        color: Color(0xFFCBD5E1)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Color(0xFF6C5CE7),
                Color(0xFF00835D),
                Color(0xFFF59E0B),
                Colors.pinkAccent,
                Colors.lightBlueAccent,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultHeroCard(PaymentProfile p) {
    return AnimatedHeroCard(
      profile: p,
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileDetailView(
              profile: p,
              onProfilesChanged: _loadData,
            ),
          ),
        );
        _loadData();
      },
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.12), width: 1.5),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: color,
                        height: 1.1),
                  ),
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF64748B)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(String title, String subtitle, IconData icon,
      Color iconColor, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A)),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 10, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(String id, String label, IconData? icon) {
    final isSelected = _categoryFilter == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _categoryFilter = id;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C5CE7) : Colors.white,
          border: Border.all(
              color: isSelected
                  ? const Color(0xFF6C5CE7)
                  : const Color(0xFFE2E8F0),
              width: 1.5),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 14,
                  color: isSelected ? Colors.white : const Color(0xFF64748B)),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.qr_code_2,
                  size: 38, color: Color(0xFF6C5CE7)),
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No search results'
                  : 'No payment profiles yet',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A)),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                _searchQuery.isNotEmpty
                    ? 'Try checking spelling or search with a different keyword.'
                    : 'Add your first bank account, JazzCash, or Easypaisa to generate a profile QR instantly.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 13, color: const Color(0xFF94A3B8), height: 1.45),
              ),
            ),
          ],
        ),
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

class AnimatedHeroCard extends StatefulWidget {
  final PaymentProfile profile;
  final VoidCallback onTap;

  const AnimatedHeroCard(
      {super.key, required this.profile, required this.onTap});

  @override
  State<AnimatedHeroCard> createState() => _AnimatedHeroCardState();
}

class _AnimatedHeroCardState extends State<AnimatedHeroCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _loadUser();
  }

  void _loadUser() async {
    final user = await StorageService.loadUser();
    final profiles = await StorageService.loadProfiles();
    if (mounted && user != null) {
      setState(() {
        _payload = StorageService.generateUnifiedPayload(user, profiles);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _obscureAccount = true;
  String? _payload;

  Color _parse(String hexStr) {
    try {
      final clean = hexStr.replaceAll('#', '').trim();
      return Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      return Colors.purple;
    }
  }

  Future<void> _shareQR(String payload, String bankName) async {
    try {
      final painter = QrPainter(
        data: payload,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.Q,
        color: const Color(0xFF0F172A),
        emptyColor: Colors.white,
      );

      final picData =
          await painter.toImageData(600, format: ui.ImageByteFormat.png);
      if (picData != null) {
        final buffer = picData.buffer.asUint8List();
        final xFile = XFile.fromData(buffer,
            mimeType: 'image/png', name: 'zmaqr_$bankName.png');
        await Share.shareXFiles(
          [xFile],
          text: 'Here is my ZmaQR code for $bankName!',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share QR: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bank = StorageService.getBankById(widget.profile.bankId);

    List<Color> gradientColors;
    if (widget.profile.customTheme != null &&
        widget.profile.customTheme!.isNotEmpty) {
      final hexes = widget.profile.customTheme!.split(',');
      gradientColors = [_parse(hexes[0]), _parse(hexes[1])];
    } else {
      final matches = RegExp(r'#([A-Fa-f0-9]{6})').allMatches(bank.accentGradient);
      if (matches.length >= 2) {
        gradientColors = [
          _parse(matches.elementAt(0).group(0)!),
          _parse(matches.elementAt(1).group(0)!)
        ];
      } else {
        final primary = _parse(bank.primaryColor);
        gradientColors = [primary.withOpacity(0.85), primary];
      }
    }

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, scaleVal, child) {
        return Transform.scale(
          scale: 0.85 + (scaleVal * 0.15),
          child: Opacity(
            opacity: scaleVal,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Shift alignment for liquid breathing gradient effect
            final alignmentX = -1.0 + (_controller.value * 2.0);
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment(alignmentX, -1.0),
                  end: Alignment(-alignmentX, 1.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: gradientColors.last
                        .withOpacity(0.35 + (_controller.value * 0.1)),
                    blurRadius: 16 + (_controller.value * 8),
                    offset: Offset(0, 8 + (_controller.value * 4)),
                  )
                ],
              ),
              child: child,
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // TOP HEADER
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: bank.logoPath != null
                        ? Image.asset(
                            bank.logoPath!,
                            fit: BoxFit.contain,
                          )
                        : Center(
                            child: Text(
                              bank.shortName,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          bank.name,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.1),
                        ),
                        Text(
                          widget.profile.nickname,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star,
                            color: Color(0xFFFFD700), size: 12),
                        const SizedBox(width: 4),
                        Text(
                          'Default',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // UNIVERSAL QR TITLE
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Universal QR',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.white),
                  ),
                  Text(
                    'Scan to view payment methods',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.85)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // CENTER QR
              if (_payload != null)
                AnimatedScannerQR(
                  payload: _payload!,
                  size: 190,
                )
              else
                const SizedBox(height: 190, child: Center(child: CircularProgressIndicator(color: Colors.white))),

              const SizedBox(height: 24),

              // BOTTOM DETAILS
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _obscureAccount
                              ? _maskAccount(widget.profile.iban ??
                                  widget.profile.accountNumber)
                              : (widget.profile.iban ??
                                  widget.profile.accountNumber),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(
                              () => _obscureAccount = !_obscureAccount),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.4),
                                  width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _obscureAccount
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _obscureAccount ? 'Show' : 'Hide',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                          ),
                          child: Text(
                            widget.profile.accountTitle.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () async {
                        final user = await StorageService.loadUser();
                        final payload = StorageService.generateSinglePayload(user!, widget.profile);
                        _shareQR(payload, bank.name);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 1.5),
                        ),
                        child: const Icon(Icons.ios_share_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _maskAccount(String account) {
    if (account.length <= 12) return account;
    final firstPart = account.substring(0, 9);
    final lastPart = account.substring(account.length - 4);
    return '$firstPart •••• •••• $lastPart';
  }
}

class AnimatedScannerQR extends StatefulWidget {
  final String payload;
  final double size;

  const AnimatedScannerQR({
    super.key,
    required this.payload,
    this.size = 220,
  });

  @override
  State<AnimatedScannerQR> createState() => _AnimatedScannerQRState();
}

class _AnimatedScannerQRState extends State<AnimatedScannerQR>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * 0.03); // Subtle 3% scale pulse

        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(0.15 + (_controller.value * 0.05)),
                  blurRadius: 20 + (_controller.value * 10),
                  offset: Offset(0, 10 + (_controller.value * 5)),
                )
              ],
            ),
            child: Stack(
              children: [
                Center(
                  child: QrImageView(
                    data: widget.payload,
                    version: QrVersions.auto,
                    size: widget.size - 24,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF0F172A),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
