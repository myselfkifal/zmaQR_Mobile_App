import 'dart:io';
import 'package:flutter/material.dart';
import '../models/payment_profile.dart';

class BankLogo extends StatelessWidget {
  final BankInfo bank;
  final double size;
  final double? borderRadius;
  final BoxBorder? border;

  const BankLogo({
    super.key,
    required this.bank,
    this.size = 44,
    this.borderRadius,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final double radius = borderRadius ?? (size / 2);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: bank.logoPath != null
          ? Padding(
              padding: EdgeInsets.all(size * 0.18),
              child: Image.asset(
                bank.logoPath!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    _buildFallback(context),
              ),
            )
          : _buildFallback(context),
    );
  }

  Widget _buildFallback(BuildContext context) {
    // Parse CSS accentGradient style or fall back to primaryColor
    // CSS accentGradient format: "linear-gradient(135deg, #00c86b 0%, #006636 100%)"
    Color primary = _parseColor(bank.primaryColor);

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary,
      ),
      child: Text(
        bank.shortName.length > 3
            ? bank.shortName.substring(0, 3)
            : bank.shortName,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.32,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Color _parseColor(String hexStr) {
    try {
      final cleanHex = hexStr.replaceAll('#', '').trim();
      if (cleanHex.length == 6) {
        return Color(int.parse('FF$cleanHex', radix: 16));
      }
      return Colors.purple;
    } catch (_) {
      return Colors.purple;
    }
  }
}
