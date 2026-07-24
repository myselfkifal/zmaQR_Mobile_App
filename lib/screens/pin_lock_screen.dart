import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import '../services/storage_service.dart';

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const PinLockScreen({super.key, required this.onUnlocked});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final List<String> _pin = ['', '', '', ''];
  String _error = '';
  String _savedPin = '1234';
  bool _bioEnabled = false;

  final LocalAuthentication _auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final p = await StorageService.getPin();
    final bio = await StorageService.isBiometricEnabled();
    setState(() {
      _savedPin = p;
      _bioEnabled = bio;
    });
    if (_bioEnabled) {
      Future.delayed(const Duration(milliseconds: 500), _authenticate);
    }
  }

  Future<void> _authenticate() async {
    if (!_bioEnabled) return;
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      if (!canCheck && !isDeviceSupported) return;

      final didAuthenticate = await _auth.authenticate(
        localizedReason: 'Please authenticate to unlock ZmaQR',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (didAuthenticate && mounted) {
        widget.onUnlocked();
      }
    } catch (e) {
      // Graceful fallback to PIN
    }
  }

  void _onKeyPress(String val) {
    setState(() {
      _error = '';
    });
    final emptyIdx = _pin.indexOf('');
    if (emptyIdx != -1) {
      setState(() {
        _pin[emptyIdx] = val;
      });

      if (emptyIdx == 3) {
        final entered = _pin.join();
        if (entered == _savedPin) {
          Future.delayed(const Duration(milliseconds: 300), widget.onUnlocked);
        } else {
          Future.delayed(const Duration(milliseconds: 400), () {
            setState(() {
              _error = 'Incorrect PIN. Try again.';
              _pin.fillRange(0, 4, '');
            });
          });
        }
      }
    }
  }

  void _onBackspace() {
    final filledIdxs = _pin
        .asMap()
        .entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => e.key)
        .toList();
    if (filledIdxs.isNotEmpty) {
      setState(() {
        _pin[filledIdxs.last] = '';
        _error = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            // Security Icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withOpacity(0.15), width: 1.5),
              ),
              child: const Icon(
                Icons.lock_outline,
                size: 32,
                color: Color(0xFFFDE68A),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Enter App PIN',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'ZmaQR is locked to protect your profiles',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 36),
            // Dots indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final filled = _pin[index].isNotEmpty;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? const Color(0xFF6C5CE7)
                        : Colors.white.withOpacity(0.2),
                    boxShadow: filled
                        ? [
                            BoxShadow(
                              color: const Color(0xFF6C5CE7).withOpacity(0.6),
                              blurRadius: 10,
                            )
                          ]
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Text(
              _error,
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFEF4444),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            // Custom Keypad
            Container(
              constraints: const BoxConstraints(maxWidth: 280),
              padding: const EdgeInsets.only(bottom: 40),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 24,
                ),
                itemBuilder: (context, index) {
                  if (index == 9) {
                    // Backspace
                    return IconButton(
                      onPressed: _onBackspace,
                      icon: Icon(Icons.backspace_outlined,
                          color: Colors.white.withOpacity(0.7), size: 24),
                    );
                  }
                  if (index == 11) {
                    // Biometric button
                    return _bioEnabled ? IconButton(
                      onPressed: _authenticate,
                      icon: Icon(Icons.fingerprint,
                          color: Colors.white.withOpacity(0.7), size: 32),
                    ) : const SizedBox.shrink();
                  }
                  final key = index == 10 ? '0' : '${index + 1}';
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.08), width: 1.5),
                    ),
                    child: InkWell(
                      onTap: () => _onKeyPress(key),
                      customBorder: const CircleBorder(),
                      child: Center(
                        child: Text(
                          key,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
