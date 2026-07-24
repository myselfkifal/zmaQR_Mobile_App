import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/app_user.dart';
import '../../models/payment_profile.dart';
import '../../services/storage_service.dart';
import '../../services/cloud_service.dart';
import '../../widgets/bank_logo.dart';
import 'add_profile_view.dart';
import 'payer_flow_view.dart';

class ProfileDetailView extends StatefulWidget {
  final PaymentProfile profile;
  final VoidCallback onProfilesChanged;

  const ProfileDetailView({
    super.key,
    required this.profile,
    required this.onProfilesChanged,
  });

  @override
  State<ProfileDetailView> createState() => _ProfileDetailViewState();
}

class _ProfileDetailViewState extends State<ProfileDetailView> {
  late PaymentProfile _profile;
  AppUser? _user;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _loadUser();
  }

  void _loadUser() async {
    final user = await StorageService.loadUser();
    if (mounted) {
      setState(() {
        _user = user;
      });
    }
  }

  void _copyText(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✓ $label copied to clipboard!')),
    );
  }

  void _deleteProfile() async {
    final showConfirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Delete Payment Profile?',
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Text(
            'Are you sure you want to remove this profile from ZmaQR? This cannot be undone.',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, color: const Color(0xFF64748B)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626)),
              child: Text(
                'Delete',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (showConfirm == true) {
      final list = await StorageService.loadProfiles();
      list.removeWhere((p) => p.id == _profile.id);
      await StorageService.saveProfiles(list);
      await CloudService.deleteProfile(_profile.id);
      widget.onProfilesChanged();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment profile deleted')),
        );
      }
    }
  }

  void _setDefault() async {
    final list = await StorageService.loadProfiles();
    final updated =
        list.map((p) => p.copyWith(isDefault: p.id == _profile.id)).toList();
    await StorageService.saveProfiles(updated);
    
    // Sync all updated profiles to cloud since multiple may have changed (default removed from one, added to another)
    if (_user != null && _user!.phone != null) {
      for (var p in updated) {
        await CloudService.syncProfile(p, _user!.phone!);
      }
    }
    
    widget.onProfilesChanged();
    setState(() {
      _profile = _profile.copyWith(isDefault: true);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Default payment method updated ⭐')),
    );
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
    if (_user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    final bank = StorageService.getBankById(_profile.bankId);
    final payload = StorageService.generateSinglePayload(_user!, _profile);

    List<Color> gradientColors;
    if (_profile.customTheme != null && _profile.customTheme!.isNotEmpty) {
      final hexes = _profile.customTheme!.split(',');
      gradientColors = [
        _parseColor(hexes[0]),
        _parseColor(hexes[1]),
      ];
    } else {
      final matches = RegExp(r'#([A-Fa-f0-9]{6})').allMatches(bank.accentGradient);
      if (matches.length >= 2) {
        gradientColors = [
          _parseColor(matches.elementAt(0).group(0)!),
          _parseColor(matches.elementAt(1).group(0)!)
        ];
      } else {
        final primary = _parseColor(bank.primaryColor);
        gradientColors = [primary.withOpacity(0.85), primary];
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Payment Profile',
          style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded, color: Color(0xFF6C5CE7)),
            onPressed: () {
              final payload = StorageService.generateSinglePayload(_user!, _profile);
              final bank = StorageService.getBankById(_profile.bankId);
              _shareQR(payload, bank.name);
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF6C5CE7)),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddProfileView(editing: _profile),
                ),
              );
              // Reload details
              final list = await StorageService.loadProfiles();
              final match = list.firstWhere((p) => p.id == _profile.id,
                  orElse: () => _profile);
              setState(() {
                _profile = match;
              });
              widget.onProfilesChanged();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
            onPressed: _deleteProfile,
          ),
        ],
        shape: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Glassmorphic QR Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: gradientColors.last.withOpacity(0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Stack(
                children: [
                  // Banner layout inside QR card
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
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
                                      bank.shortName.length > 3
                                          ? bank.shortName.substring(0, 3)
                                          : bank.shortName,
                                      style: GoogleFonts.plusJakartaSans(
                                        color: const Color(0xFF0F172A),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bank.name,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white),
                              ),
                              Text(
                                _profile.nickname,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.8)),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // QR Canvas
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            )
                          ],
                        ),
                        child: QrImageView(
                          data: payload,
                          version: QrVersions.auto,
                          size: 220,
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
                      const SizedBox(height: 16),
                      Text(
                        _profile.iban ?? _profile.accountNumber,
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Text(
                          _profile.accountTitle.toUpperCase(),
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                  if (_profile.isDefault) ...[
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star,
                                color: Color(0xFFFDE68A), size: 12),
                            const SizedBox(width: 4),
                            Text(
                              'Default',
                              style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Share grid actions
            Row(
              children: [
                Expanded(
                  child: _buildActionBtn(
                    icon: Icons.share_outlined,
                    label: 'Share Payload',
                    onTap: () {
                      Share.share(payload);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionBtn(
                    icon: Icons.copy_outlined,
                    label: 'Copy Payload',
                    onTap: () => _copyText(payload, 'Payment payload'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Set default button
            if (!_profile.isDefault) ...[
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _setDefault,
                  icon:
                      const Icon(Icons.star_outline, color: Color(0xFF92400E)),
                  label: Text(
                    'Set as Default Method',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF92400E),
                        fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEF3C7),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(
                          color: Color(0xFFFDE68A), width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Rows details list
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _buildDetailTile('Bank / Wallet', bank.name),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailTile('Account Title', _profile.accountTitle),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailTile('Account / Mobile', _profile.accountNumber),
                  if (_profile.iban != null) ...[
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    _buildDetailTile('IBAN', _profile.iban!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Simulator launcher button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PayerFlowView(profile: _profile),
                    ),
                  );
                },
                icon: const Icon(Icons.phone_iphone, color: Color(0xFF6C5CE7)),
                label: Text(
                  'Simulate: Someone Scans Your QR',
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6C5CE7),
                      fontSize: 14),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF6C5CE7), width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBtn(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: const Color(0xFF6C5CE7), size: 20),
        label: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF6C5CE7),
              fontSize: 13),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDetailTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 0.5),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 16, color: Color(0xFF6C5CE7)),
            onPressed: () => _copyText(value, label),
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
