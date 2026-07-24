import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/payment_profile.dart';
import '../../services/storage_service.dart';
import 'privacy_settings_view.dart';
import 'edit_profile_view.dart';
import 'change_password_view.dart';

class SettingsView extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;
  final Function(AppUser updatedUser) onUserUpdated;

  const SettingsView({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onUserUpdated,
  });

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String? _avatarBase64;

  @override
  void initState() {
    super.initState();
    _avatarBase64 = widget.user.avatarBase64;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 70, maxWidth: 500);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final base64String = base64Encode(bytes);

      setState(() {
        _avatarBase64 = base64String;
      });

      // Save instantly
      final updated = widget.user.copyWith(avatarBase64: base64String);
      await StorageService.saveUser(updated);
      widget.onUserUpdated(updated);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated!')),
        );
      }
    }
  }

  void _showAboutAppBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 24),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B7CF8), Color(0xFF5A49E3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C5CE7).withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      )
                    ]),
                child: const Icon(Icons.qr_code_2_rounded,
                    color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                'ZmaQR Mobile',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              Text(
                'Version 1.0.0',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: const Color(0xFF6C5CE7),
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Built by Zulkifal Khan and Co',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              Text(
                'ZmaQR is a modern, unified QR payment profile manager built specifically for Pakistan. Easily manage all your commercial bank accounts, digital wallets, and microfinance accounts in one secure place.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 14, color: const Color(0xFF64748B), height: 1.5),
              ),
              const SizedBox(height: 24),
              _buildFeatureRow(Icons.qr_code_scanner, 'Universal QR',
                  'Combine all accounts into a single scannable code.'),
              const SizedBox(height: 12),
              _buildFeatureRow(Icons.security, 'Bank-Grade Security',
                  'Protected by local PIN & Biometric authentication.'),
              const SizedBox(height: 12),
              _buildFeatureRow(Icons.palette, 'Premium Themes',
                  'Customize your profile cards with beautiful gradients.'),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C5CE7),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('Awesome',
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeatureRow(IconData icon, String title, String desc) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF6C5CE7), size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: const Color(0xFF0F172A))),
              Text(desc,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12, color: const Color(0xFF94A3B8))),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Centered User card info
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: const Color(0xFF6C5CE7),
                    backgroundImage: widget.user.avatarBase64 != null
                        ? MemoryImage(base64Decode(widget.user.avatarBase64!))
                        : null,
                    child: widget.user.avatarBase64 == null
                        ? Text(
                            widget.user.name.substring(0, 1).toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900),
                          )
                        : null,
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.user.name,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A)),
            ),
            Text(
              widget.user.handle,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: const Color(0xFF6C5CE7),
                  fontWeight: FontWeight.bold),
            ),
            if (widget.user.phone != null) ...[
              Text(
                widget.user.phone!,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.bold),
              ),
            ],
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '✓ Verified Account',
                style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF16A34A),
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 30),

            // Settings rows
            _buildSectionHeader('Account'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _buildSettingsRow(
                    icon: Icons.person_outline,
                    title: 'Edit Profile Details',
                    subtitle: 'Name, username, email & phone',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditProfileView(
                            user: widget.user,
                            onUserUpdated: widget.onUserUpdated,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  _buildSettingsRow(
                    icon: Icons.lock_outline,
                    title: 'Change Password',
                    subtitle: 'Update your account password',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChangePasswordView(
                            user: widget.user,
                            onUserUpdated: widget.onUserUpdated,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionHeader('Security & System'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _buildSettingsRow(
                    icon: Icons.shield_outlined,
                    title: 'Privacy & Security',
                    subtitle: 'Passcode PIN, storage & resets',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const PrivacySettingsView()),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // About section info
            _buildSectionHeader('About'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _buildSettingsRow(
                    icon: Icons.info_outline_rounded,
                    title: 'About the App',
                    subtitle: 'Version, features & app info',
                    onTap: _showAboutAppBottomSheet,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Sign out
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout, color: Color(0xFFDC2626)),
                label: Text(
                  'Sign Out',
                  style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFDC2626),
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  backgroundColor: const Color(0xFFFEF2F2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title.toUpperCase(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2FF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF6C5CE7), size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: const Color(0xFF0F172A)),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.plusJakartaSans(
            fontSize: 12, color: const Color(0xFF94A3B8)),
      ),
      trailing:
          const Icon(Icons.chevron_right, color: Color(0xFFCBD5E1), size: 20),
      onTap: onTap,
    );
  }
}
