import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/payment_profile.dart';
import 'services/storage_service.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/cloud_service.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/username_screen.dart';
import 'screens/pin_lock_screen.dart';
import 'screens/dashboard/dashboard_shell.dart';
import 'screens/dashboard/scanned_profiles_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://ojbkbcgpemtvxgmcqhkh.supabase.co',
    anonKey: 'sb_publishable_cFVf2AbmgW8abnoV9aavNg_jaKNNsVb',
  );

  runApp(const ZmaQRApp());
}

class ZmaQRApp extends StatelessWidget {
  const ZmaQRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZmaQR Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C5CE7)),
        useMaterial3: true,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6C5CE7), width: 2),
          ),
        ),
      ),
      builder: (context, child) {
        return Scaffold(
          backgroundColor:
              const Color(0xFF0F172A), // Dark slate page background
          body: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // If on desktop screen, render inside a centered mock mobile device viewport
                if (constraints.maxWidth > 1370) {
                  return FittedBox(
                    fit: BoxFit.contain,
                    child: Container(
                      width: 390,
                      height: 844,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.4),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: child,
                    ),
                  );
                }
                // On real mobile device, display fullscreen
                return child ?? const SizedBox.shrink();
              },
            ),
          ),
        );
      },
      home: const FlowController(),
    );
  }
}

class FlowController extends StatefulWidget {
  const FlowController({super.key});

  @override
  State<FlowController> createState() => _FlowControllerState();
}

class _FlowControllerState extends State<FlowController> {
  String _step =
      'splash'; // splash, onboarding, auth, otp, username, lock, dashboard
  AppUser? _user;
  String _pendingName = '';
  String _pendingEmail = '';
  String _pendingPhone = '';
  bool _isLoginFlow = false;
  String _scannedPayerName = '';
  String _scannedPayerHandle = '';
  List<PaymentProfile> _scannedProfiles = [];
  String? _deepLinkError;
  String? _debugUrl;

  @override
  void initState() {
    super.initState();
    _checkInitialState();
  }

  void _checkInitialState() async {
    final uri = Uri.base;
    final uriStr = uri.toString();
    String? dataParam;
    
    if (uri.queryParameters.containsKey('data')) {
      dataParam = uri.queryParameters['data'];
    } else if (uriStr.contains('data=')) {
      final parts = uriStr.split('data=');
      if (parts.length > 1) {
        dataParam = parts[1].split('&').first;
      }
    }

    if (dataParam != null) {
      try {
        final base64String = dataParam;
        
        // Add padding if missing
        String normalized = base64String;
        while (normalized.length % 4 != 0) {
          normalized += '=';
        }
        
        final jsonString = utf8.decode(base64Url.decode(normalized));
        final payload = json.decode(jsonString);

        if (payload.containsKey('zmaqr') && payload['zmaqr'] == 'v1') {
          final userInfo = payload['u'];
          final List<dynamic> profilesData = payload['p'];

          final List<PaymentProfile> scannedList = profilesData.map((map) {
            return PaymentProfile(
              id: 'scanned_${map['b']}_${DateTime.now().millisecondsSinceEpoch}',
              nickname: map['t'],
              bankId: map['b'],
              accountTitle: map['t'],
              accountNumber: map['a'],
              iban: map['i'],
              profileType: 'personal',
              isDefault: false,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
            );
          }).toList();

          setState(() {
            _scannedPayerName = userInfo['n'];
            _scannedPayerHandle = userInfo['h'];
            _scannedProfiles = scannedList;
            _step = 'scanned';
          });
          return; // Skip standard flow
        }
      } catch (e) {
        setState(() {
          _deepLinkError = e.toString();
          _debugUrl = uriStr;
          _step = 'deeplink_error';
        });
        return;
      }
    }
  }

  void _onSplashDone() async {
    final user = await StorageService.loadUser();
    final pinEnabled = await StorageService.isPinEnabled();

    if (user != null) {
      setState(() {
        _user = user;
        _step = pinEnabled ? 'lock' : 'dashboard';
      });
    } else {
      setState(() {
        _step = 'onboarding';
      });
    }
  }

  void _onLogout() async {
    await StorageService.clearUser();
    setState(() {
      _user = null;
      _step = 'auth';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 'deeplink_error') {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text('Failed to load QR code profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Error: $_deepLinkError', style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                Text('URL: $_debugUrl', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => setState(() => _step = 'splash'),
                  child: const Text('Go to App'),
                )
              ],
            ),
          ),
        ),
      );
    }
    if (_step == 'scanned') {
      return ScannedProfilesView(
        payerName: _scannedPayerName,
        payerHandle: _scannedPayerHandle,
        profiles: _scannedProfiles,
        onClose: () {
          // Send them back to onboarding since they don't have a session
          setState(() => _step = 'splash');
        },
      );
    }
    if (_step == 'splash') {
      return SplashScreen(onDone: _onSplashDone);
    }
    if (_step == 'onboarding') {
      return OnboardingScreen(onDone: () => setState(() => _step = 'auth'));
    }
    if (_step == 'auth') {
      return AuthScreen(
        onDone: (name, email, phone, isLogin) async {
          setState(() {
            _pendingName = name;
            _pendingEmail = email;
            _pendingPhone = phone;
            _isLoginFlow = isLogin;
          });
          
          try {
            await CloudService.sendEmailOtp(email);
            setState(() {
              _step = 'otp';
            });
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to send OTP: $e')),
            );
          }
        },
      );
    }
    if (_step == 'otp') {
      return OtpScreen(
        email: _pendingEmail,
        onVerified: () async {
          if (_isLoginFlow) {
            // Check if they exist in public.users
            final cloudUser = await CloudService.login(_pendingEmail);
            if (cloudUser != null) {
              await StorageService.saveUser(cloudUser);
              final profiles = await CloudService.getProfiles(cloudUser.handle);
              await StorageService.saveProfiles(profiles);
              
              setState(() {
                _user = cloudUser;
                _step = 'dashboard';
              });
              return;
            }
            // If they don't exist in public.users, they need to finish setup
          }
          setState(() => _step = 'username');
        },
        onBack: () => setState(() => _step = 'auth'),
      );
    }
    if (_step == 'username') {
      return UsernameScreen(
        name: _pendingName,
        onDone: (handle) async {
          final user = AppUser(
            name: _pendingName,
            handle: handle,
            email: _pendingEmail,
            phone: _pendingPhone.isNotEmpty ? _pendingPhone : null,
            isVerified: true,
          );
          
          try {
            final cloudUser = await CloudService.register(user);
            if (cloudUser != null) {
              await StorageService.saveUser(cloudUser);
              await StorageService.saveProfiles([]); // Clear local profiles on fresh signup
              setState(() {
                _user = cloudUser;
                _step = 'dashboard';
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to register. Please try again.')),
              );
            }
          } catch (e) {
            if (e.toString().contains('HANDLE_TAKEN')) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('⚠️ That @handle is already taken by someone else! Please try another one.')),
              );
            } else if (e.toString().contains('PHONE_TAKEN')) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('⚠️ That phone number is already registered! Please log in instead.')),
              );
            } else if (e.toString().contains('DB_ERROR')) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Database Error: ${e.toString().replaceAll('Exception: DB_ERROR: ', '')}'),
                  duration: const Duration(seconds: 5),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('An unexpected error occurred: $e')),
              );
            }
          }
        },
      );
    }
    if (_step == 'lock') {
      return PinLockScreen(
        onUnlocked: () => setState(() => _step = 'dashboard'),
      );
    }
    if (_step == 'dashboard' && _user != null) {
      return DashboardShell(
        user: _user!,
        onLogout: _onLogout,
      );
    }

    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
