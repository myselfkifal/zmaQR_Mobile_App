import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/cloud_service.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final VoidCallback onVerified;
  final VoidCallback onBack;

  const OtpScreen({
    super.key,
    required this.email,
    required this.onVerified,
    required this.onBack,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<String> _otp = List.generate(8, (_) => '');
  final List<FocusNode> _focusNodes = List.generate(8, (_) => FocusNode());
  final List<TextEditingController> _controllers =
      List.generate(8, (_) => TextEditingController());

  int _timerCount = 30;
  late Timer _timer;
  String _error = '';
  bool _isVerified = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNodes[0]);
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerCount > 0) {
        setState(() {
          _timerCount--;
        });
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var ctrl in _controllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _onDigitChange(int idx, String val) {
    if (val.length > 1) {
      // Handle paste
      for (int i = 0; i < val.length && (idx + i) < 8; i++) {
        _controllers[idx + i].text = val[i];
        _otp[idx + i] = val[i];
      }
      setState(() {
        _error = '';
      });
      
      final nextIdx = idx + val.length;
      if (nextIdx < 8) {
        FocusScope.of(context).requestFocus(_focusNodes[nextIdx]);
      } else {
        FocusScope.of(context).unfocus();
        if (_otp.every((d) => d.isNotEmpty)) _verifyCode();
      }
      return;
    }

    setState(() {
      _otp[idx] = val;
      _error = '';
    });

    if (val.isNotEmpty && idx < 7) {
      FocusScope.of(context).requestFocus(_focusNodes[idx + 1]);
    }

    if (_otp.every((d) => d.isNotEmpty)) {
      _verifyCode();
    }
  }

  void _onKeyPress(int idx, RawKeyEvent event) {
    // Backspace handling
  }

  Future<void> _verifyCode() async {
    final entered = _otp.join();
    if (entered.length < 8) return;

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      // Call CloudService to verify
      await CloudService.verifyEmailOtp(widget.email, entered);
      
      if (mounted) {
        setState(() {
          _isVerified = true;
          _isLoading = false;
        });
        Future.delayed(const Duration(milliseconds: 700), widget.onVerified);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Incorrect code. Please try again.';
          _isLoading = false;
          for (var ctrl in _controllers) {
            ctrl.clear();
          }
          _otp.fillRange(0, 8, '');
        });
        FocusScope.of(context).requestFocus(_focusNodes[0]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 50, 24, 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF3730A3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_back,
                              color: Colors.white, size: 15),
                          const SizedBox(width: 6),
                          Text(
                            'Back',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.verified_user_outlined,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Verify Email',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                        height: 1.4,
                      ),
                      children: [
                        const TextSpan(text: 'We sent an 8-digit code to\n'),
                        TextSpan(
                          text: widget.email,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  // OTP input boxes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(8, (index) {
                      return SizedBox(
                        width: 35,
                        height: 50,
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          onChanged: (val) => _onDigitChange(index, val),
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF6C5CE7),
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.zero,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0), width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: _otp[index].isNotEmpty
                                    ? const Color(0xFF6C5CE7)
                                    : const Color(0xFFE2E8F0),
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: Color(0xFF6C5CE7), width: 2),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  if (_error.isNotEmpty) ...[
                    Text(
                      _error,
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFFDC2626),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_isVerified) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline,
                            color: Color(0xFF16A34A), size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Verified successfully!',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF16A34A),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed:
                          _otp.any((d) => d.isEmpty) ? null : _verifyCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C5CE7),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white),
                              ),
                            )
                          : Text(
                              'Verify Code',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Timer counts
                  Center(
                    child: _timerCount > 0
                        ? RichText(
                            text: TextSpan(
                              style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF94A3B8), fontSize: 13),
                              children: [
                                const TextSpan(text: 'Resend code in '),
                                TextSpan(
                                  text: '${_timerCount}s',
                                  style: const TextStyle(
                                    color: Color(0xFF6C5CE7),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _timerCount = 30;
                                _startTimer();
                              });
                            },
                            icon: const Icon(Icons.refresh,
                                size: 15, color: Color(0xFF6C5CE7)),
                            label: Text(
                              'Resend Code',
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFF6C5CE7),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '💡 Demo tip: Enter any 4 digits (e.g. 1234)',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
