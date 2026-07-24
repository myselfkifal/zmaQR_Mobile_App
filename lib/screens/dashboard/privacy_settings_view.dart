import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import '../../services/storage_service.dart';

class PrivacySettingsView extends StatefulWidget {
  const PrivacySettingsView({super.key});

  @override
  State<PrivacySettingsView> createState() => _PrivacySettingsViewState();
}

class _PrivacySettingsViewState extends State<PrivacySettingsView> {
  bool _pinEnabled = false;
  bool _biometricEnabled = false;
  String _pin = '1234';
  final _pinController = TextEditingController();
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _loadSettings() async {
    final enabled = await StorageService.isPinEnabled();
    final bioEnabled = await StorageService.isBiometricEnabled();
    final p = await StorageService.getPin();
    setState(() {
      _pinEnabled = enabled;
      _biometricEnabled = bioEnabled;
      _pin = p;
    });
  }

  void _togglePin(bool value) async {
    await StorageService.setPinEnabled(value);
    setState(() {
      _pinEnabled = value;
    });
    if (!value && _biometricEnabled) {
       // Also turn off biometrics if PIN is turned off
       _toggleBiometric(false);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              value ? 'Passcode lock activated!' : 'Passcode lock disabled.')),
    );
  }

  void _toggleBiometric(bool value) async {
    if (value) {
      // Check if device supports it before enabling
      try {
        final canCheck = await _auth.canCheckBiometrics;
        final isSupported = await _auth.isDeviceSupported();
        if (!canCheck || !isSupported) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Biometric authentication is not supported or not set up on this device.')),
          );
          return;
        }
        // Actually prompt the user to make sure it's them
        final didAuthenticate = await _auth.authenticate(
          localizedReason: 'Verify your identity to enable biometric unlock',
          options: const AuthenticationOptions(stickyAuth: true),
        );
        if (!didAuthenticate) return;
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        return;
      }
    }

    await StorageService.setBiometricEnabled(value);
    setState(() {
      _biometricEnabled = value;
    });
    
    // Automatically enable PIN if biometrics is enabled, as fallback
    if (value && !_pinEnabled) {
      await StorageService.setPinEnabled(true);
      setState(() { _pinEnabled = true; });
    }
  }

  void _showChangePinDialog() {
    _pinController.text = _pin;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Change App PIN',
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter a 4-digit security PIN to restrict access to your payment vault.',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 13, color: const Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _pinController,
                maxLength: 4,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final entered = _pinController.text;
                if (entered.length == 4) {
                  await StorageService.setPin(entered);
                  setState(() {
                    _pin = entered;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN updated successfully!')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C5CE7)),
              child: Text(
                'Save PIN',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Erase All Data?',
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: const Color(0xFFDC2626)),
          ),
          content: Text(
            'This action is irreversible. All your payment profiles, username handle, and PIN lock configurations will be permanently deleted from this device.',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, color: const Color(0xFF64748B), height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await StorageService.resetApp();
                if (mounted) {
                  Navigator.pop(context);
                  // Restart App
                  // In Flutter, we can pop back to splash or force exit/reload
                  // For convenience, clear preferences and let parent state controller handle reload
                  // We show a splash restart message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Data cleared! Restarting ZmaQR...')),
                  );
                  Future.delayed(const Duration(milliseconds: 1000), () {
                    // Let app rebuild
                    // Under Android/iOS, this will reset
                    // We call exit(0) or let it navigate
                    // For demo, just reload
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626)),
              child: Text(
                'Permanently Delete',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Privacy & Security',
          style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        shape: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Safe Local storage banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFA7F3D0), width: 1.5),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.security,
                      color: Color(0xFF059669), size: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '100% Client-Side Privacy',
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: const Color(0xFF065F46)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'All data is encrypted and saved directly in your phone\'s local storage. ZmaQR has no databases, no tracking cookies, and never sends your details to any servers.',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF047857),
                              height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionHeader('Access Control'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _pinEnabled,
                    onChanged: _togglePin,
                    title: Text(
                      'App Passcode Lock',
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: const Color(0xFF0F172A)),
                    ),
                    subtitle: Text(
                      'Require PIN code on app startup',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12, color: const Color(0xFF94A3B8)),
                    ),
                    activeColor: const Color(0xFF6C5CE7),
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  SwitchListTile(
                    value: _biometricEnabled,
                    onChanged: _toggleBiometric,
                    title: Text(
                      'Fingerprint / Face ID',
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: const Color(0xFF0F172A)),
                    ),
                    subtitle: Text(
                      'Unlock app with biometric authentication',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12, color: const Color(0xFF94A3B8)),
                    ),
                    activeColor: const Color(0xFF6C5CE7),
                  ),
                  if (_pinEnabled) ...[
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ListTile(
                      title: Text(
                        'Change Security PIN',
                        style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: const Color(0xFF0F172A)),
                      ),
                      subtitle: Text(
                        'Current PIN: $_pin',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, color: const Color(0xFF94A3B8)),
                      ),
                      trailing: const Icon(Icons.lock_outline,
                          color: Color(0xFF6C5CE7), size: 20),
                      onTap: _showChangePinDialog,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionHeader('System Reset'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                leading: const Icon(Icons.delete_forever_outlined,
                    color: Color(0xFFDC2626)),
                title: Text(
                  'Erase App Database',
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: const Color(0xFFDC2626)),
                ),
                subtitle: Text(
                  'Delete all profiles & reset configuration',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12, color: const Color(0xFF94A3B8)),
                ),
                onTap: _showResetDialog,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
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
    );
  }
}
