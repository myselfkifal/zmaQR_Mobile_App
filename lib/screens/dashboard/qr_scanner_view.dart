import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'scanned_profiles_view.dart';
import '../../models/payment_profile.dart';

class QRScannerView extends StatefulWidget {
  const QRScannerView({super.key});

  @override
  State<QRScannerView> createState() => _QRScannerViewState();
}

class _QRScannerViewState extends State<QRScannerView> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  bool _isProcessing = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? code = barcodes.first.rawValue;
      if (code != null) {
        _processScannedCode(code);
      }
    }
  }

  void _processScannedCode(String code) {
    setState(() {
      _isProcessing = true;
    });

    try {
      final Map<String, dynamic> payload = json.decode(code);

      if (payload.containsKey('zmaqr') && payload['zmaqr'] == 'v1') {
        final userInfo = payload['u'];
        final List<dynamic> profilesData = payload['p'];

        final String payerName = userInfo['n'];
        final String payerHandle = userInfo['h'];

        final List<PaymentProfile> scannedProfiles = profilesData.map((map) {
          return PaymentProfile(
            id: 'scanned_${map['b']}_${DateTime.now().millisecondsSinceEpoch}',
            nickname: map['t'], // Use title as nickname for display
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

        // Successful scan! Stop scanner and navigate
        _scannerController.stop();
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ScannedProfilesView(
              payerName: payerName,
              payerHandle: payerHandle,
              profiles: scannedProfiles,
            ),
          ),
        );
      } else {
        _showError('Invalid ZmaQR code format.');
      }
    } catch (e) {
      _showError('This is not a valid ZmaQR code.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
    // Allow scanning again after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Scan ZmaQR',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _scannerController.torchState,
              builder: (context, state, child) {
                switch (state) {
                  case TorchState.off:
                    return const Icon(Icons.flash_off, color: Colors.white);
                  case TorchState.on:
                    return const Icon(Icons.flash_on, color: Colors.yellow);
                }
              },
            ),
            onPressed: () => _scannerController.toggleTorch(),
          ),
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _scannerController.cameraFacingState,
              builder: (context, state, child) {
                switch (state) {
                  case CameraFacing.front:
                    return const Icon(Icons.camera_front, color: Colors.white);
                  case CameraFacing.back:
                    return const Icon(Icons.camera_rear, color: Colors.white);
                }
              },
            ),
            onPressed: () => _scannerController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (context, error, child) {
              return Center(
                child: Text(
                  'Error loading camera: ${error.errorCode}',
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
          ),
          // Viewfinder Overlay
          CustomPaint(
            painter: _ScannerOverlayPainter(),
            child: const SizedBox.expand(),
          ),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF6C5CE7)),
                    const SizedBox(height: 16),
                    Text(
                      'Processing...',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.fill;

    // Create a path for the whole screen
    final Path backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Define the scanning area
    final double scanAreaSize = size.width * 0.7;
    final double left = (size.width - scanAreaSize) / 2;
    final double top = (size.height - scanAreaSize) / 2;
    final Rect scanRect = Rect.fromLTWH(left, top, scanAreaSize, scanAreaSize);

    // Create a path for the transparent cutout
    final Path cutoutPath = Path()
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(24)));

    // Subtract the cutout from the background
    final Path overlayPath = Path.combine(
        PathOperation.difference, backgroundPath, cutoutPath);

    canvas.drawPath(overlayPath, paint);

    // Draw the corner borders
    final borderPaint = Paint()
      ..color = const Color(0xFF6C5CE7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final double cornerLength = 30.0;
    
    // Top Left
    canvas.drawLine(Offset(left, top + cornerLength), Offset(left, top), borderPaint);
    canvas.drawLine(Offset(left, top), Offset(left + cornerLength, top), borderPaint);
    
    // Top Right
    canvas.drawLine(Offset(scanRect.right - cornerLength, top), Offset(scanRect.right, top), borderPaint);
    canvas.drawLine(Offset(scanRect.right, top), Offset(scanRect.right, top + cornerLength), borderPaint);
    
    // Bottom Left
    canvas.drawLine(Offset(left, scanRect.bottom - cornerLength), Offset(left, scanRect.bottom), borderPaint);
    canvas.drawLine(Offset(left, scanRect.bottom), Offset(left + cornerLength, scanRect.bottom), borderPaint);
    
    // Bottom Right
    canvas.drawLine(Offset(scanRect.right - cornerLength, scanRect.bottom), Offset(scanRect.right, scanRect.bottom), borderPaint);
    canvas.drawLine(Offset(scanRect.right, scanRect.bottom), Offset(scanRect.right, scanRect.bottom - cornerLength), borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
