import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class UsernameScreen extends StatefulWidget {
  final String name;
  final Function(String handle) onDone;

  const UsernameScreen({super.key, required this.name, required this.onDone});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  late String _suggested;
  final TextEditingController _controller = TextEditingController();

  String _status = 'idle'; // idle, checking, available, taken
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _suggested = widget.name.isNotEmpty 
        ? widget.name
            .toLowerCase()
            .replaceAll(RegExp(r'\s+'), '')
            .substring(0, widget.name.length > 12 ? 12 : widget.name.length)
        : '';
    _controller.text = _suggested;
    if (_suggested.isNotEmpty) _checkAvailability(_suggested);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String val) {
    final clean = val.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '');
    _controller.text = clean;
    _controller.selection =
        TextSelection.fromPosition(TextPosition(offset: clean.length));

    if (clean.length < 3) {
      setState(() {
        _status = 'idle';
      });
      return;
    }

    setState(() {
      _status = 'checking';
    });

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _checkAvailability(clean);
    });
  }

  void _checkAvailability(String val) {
    const taken = ['admin', 'zmaqr', 'pakistan', 'test'];
    setState(() {
      _status = taken.contains(val) ? 'taken' : 'available';
    });
  }

  void _submit() {
    if (_controller.text.length >= 3 && _status != 'taken') {
      widget.onDone('@${_controller.text}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = [
      _suggested,
      '${_suggested}123',
      '${_suggested}_pk',
      'pk$_suggested'
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 44),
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
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.alternate_email,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Choose Your Handle',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'This is how others will find and pay you on ZmaQR',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Preview card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)]),
                      border:
                          Border.all(color: const Color(0xFFC7D2FE), width: 2),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: const Color(0xFF6C5CE7),
                          child: Text(
                            widget.name.isNotEmpty ? widget.name.substring(0, 1).toUpperCase() : '?',
                            style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.name.isNotEmpty ? widget.name : 'New User',
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A)),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.alternate_email,
                                      size: 14, color: Color(0xFF6C5CE7)),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Text(
                                      _controller.text.isEmpty
                                          ? 'yourhandle'
                                          : _controller.text,
                                      style: GoogleFonts.plusJakartaSans(
                                          color: const Color(0xFF6C5CE7),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.stars,
                            color: Color(0xFF6C5CE7), size: 22),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Input handle
                  Text(
                    'Your Handle'.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF64748B),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _controller,
                    maxLength: 20,
                    onChanged: _onChanged,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A)),
                    decoration: InputDecoration(
                      prefixText: '@ ',
                      prefixStyle: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF6C5CE7),
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: _status == 'available'
                              ? Colors.green
                              : _status == 'taken'
                                  ? Colors.red
                                  : const Color(0xFFE2E8F0),
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: _status == 'available'
                              ? Colors.green
                              : _status == 'taken'
                                  ? Colors.red
                                  : const Color(0xFF6C5CE7),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Status widget
                  if (_status == 'available') ...[
                    Row(
                      children: [
                        const Icon(Icons.check_circle_outline,
                            color: Colors.green, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '@${_controller.text} is available!',
                          style: GoogleFonts.plusJakartaSans(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ] else if (_status == 'taken') ...[
                    Row(
                      children: [
                        const Icon(Icons.cancel_outlined,
                            color: Colors.red, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '@${_controller.text} is already taken',
                          style: GoogleFonts.plusJakartaSans(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ] else if (_status == 'checking') ...[
                    Text(
                      'Checking availability...',
                      style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF94A3B8), fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 24),
                  // Suggestions
                  Text(
                    'Suggestions'.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF64748B),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: suggestions.map((s) {
                      final isSelected = _controller.text == s;
                      return GestureDetector(
                        onTap: () {
                          _controller.text = s;
                          _checkAvailability(s);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEEF2FF)
                                : const Color(0xFFF8FAFC),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF6C5CE7)
                                  : const Color(0xFFE2E8F0),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '@$s',
                            style: GoogleFonts.plusJakartaSans(
                              color: isSelected
                                  ? const Color(0xFF6C5CE7)
                                  : const Color(0xFF475569),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed:
                          _controller.text.length < 3 || _status == 'taken'
                              ? null
                              : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C5CE7),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Confirm Handle & Continue',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward,
                              color: Colors.white, size: 18),
                        ],
                      ),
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
