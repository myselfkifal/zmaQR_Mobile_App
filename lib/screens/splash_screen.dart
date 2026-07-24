import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onDone;

  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _orbController;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    
    // Pulse animation for the logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Orb movement animation
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // Fake loading delay
    _timer = Timer(const Duration(milliseconds: 2200), () {
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pulseController.dispose();
    _orbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29), // Deep dark space background
      body: Stack(
        children: [
          // Animated Background Orbs
          AnimatedBuilder(
            animation: _orbController,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.15 + math.sin(_orbController.value * 2 * math.pi) * 60,
                    left: MediaQuery.of(context).size.width * 0.1 + math.cos(_orbController.value * 2 * math.pi) * 40,
                    child: _buildOrb(const Color(0xFF8B5CF6), 280),
                  ),
                  Positioned(
                    bottom: MediaQuery.of(context).size.height * 0.1 + math.cos(_orbController.value * 2 * math.pi) * 50,
                    right: MediaQuery.of(context).size.width * 0.05 + math.sin(_orbController.value * 2 * math.pi) * 70,
                    child: _buildOrb(const Color(0xFF3B82F6), 320),
                  ),
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.45 + math.sin(_orbController.value * 2 * math.pi + math.pi) * 50,
                    right: MediaQuery.of(context).size.width * 0.2 + math.cos(_orbController.value * 2 * math.pi + math.pi) * 50,
                    child: _buildOrb(const Color(0xFFEC4899), 220),
                  ),
                ],
              );
            },
          ),
          
          // Glassmorphism blur overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
              child: Container(
                color: Colors.black.withValues(alpha: 0.15),
              ),
            ),
          ),

          // Main Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Pulsing Logo as loading indicator
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_pulseController.value * 0.12),
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(35),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2 + (_pulseController.value * 0.4)), 
                            width: 2
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF8B5CF6).withValues(alpha: 0.3 + (_pulseController.value * 0.4)),
                              blurRadius: 40,
                              spreadRadius: 8 * _pulseController.value,
                            )
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 54,
                          color: Colors.white.withValues(alpha: 0.8 + (_pulseController.value * 0.2)),
                        ),
                      ),
                    );
                  }
                ),
                const SizedBox(height: 48),
                
                // Typography
                Text(
                  'ZmaQR',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -1.2,
                    shadows: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      )
                    ]
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Pakistan's Digital Payment Profile",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.9),
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Secure • Fast • Unified",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.5),
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
          
          // Modern minimal loader at the bottom
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withValues(alpha: 0.8)),
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'INITIALIZING',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4.0,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.65),
      ),
    );
  }
}
