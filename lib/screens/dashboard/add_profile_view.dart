import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/payment_profile.dart';
import '../../services/storage_service.dart';
import '../../services/cloud_service.dart';
import '../../widgets/bank_logo.dart';

class AddProfileView extends StatefulWidget {
  final PaymentProfile? editing;

  const AddProfileView({super.key, this.editing});

  @override
  State<AddProfileView> createState() => _AddProfileViewState();
}

class _AddProfileViewState extends State<AddProfileView> {
  BankInfo? _selectedBank;
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _accountNumber = '';
  String _iban = '';
  String _nickname = '';
  String? _customTheme;
  String _searchQuery = '';

  final List<Map<String, String>> _premiumThemes = [
    {'name': 'Default', 'value': ''},
    {'name': 'Ocean Blue', 'value': '00C6FF,0072FF'},
    {'name': 'Cyberpunk', 'value': 'FF007A,7928CA'},
    {'name': 'Midnight Dark', 'value': '141E30,243B55'},
    {'name': 'Sunset', 'value': 'FF416C,FF4B2B'},
    {'name': 'Emerald', 'value': '11998E,38EF7D'},
    {'name': 'Gold', 'value': 'BF953F,FCF6BA'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.editing != null) {
      _selectedBank = StorageService.getBankById(widget.editing!.bankId);
      _title = widget.editing!.accountTitle;
      _accountNumber = widget.editing!.accountNumber;
      _iban = widget.editing!.iban ?? '';
      _nickname = widget.editing!.nickname;
      _customTheme = widget.editing!.customTheme;
    }
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate() && _selectedBank != null) {
      _formKey.currentState!.save();

      final profiles = await StorageService.loadProfiles();

      final isNew = widget.editing == null;
      final profile = PaymentProfile(
        id: isNew
            ? 'p-${DateTime.now().millisecondsSinceEpoch}'
            : widget.editing!.id,
        nickname: _nickname.isEmpty ? _selectedBank!.name : _nickname,
        bankId: _selectedBank!.id,
        accountTitle: _title.toUpperCase(),
        accountNumber: _accountNumber,
        iban: _iban.isEmpty ? null : _iban.toUpperCase(),
        profileType: widget.editing?.profileType ?? 'personal',
        isDefault: widget.editing?.isDefault ?? false,
        customTheme: _customTheme,
        createdAt:
            widget.editing?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      if (isNew) {
        profiles.insert(0, profile);
      } else {
        final idx = profiles.indexWhere((p) => p.id == profile.id);
        if (idx != -1) {
          profiles[idx] = profile;
        }
      }

      await StorageService.saveProfiles(profiles);

      final user = await StorageService.loadUser();
      if (user != null && user.phone != null) {
        await CloudService.syncProfile(profile, user.phone!);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(isNew
                  ? '✅ Payment profile created!'
                  : 'Profile changes saved.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;

    if (_selectedBank == null) {
      // Step 1: Select bank list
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
            'Select Method',
            style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.bold,
                fontSize: 18),
          ),
          shape: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TextField(
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.toLowerCase();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Search banks and wallets...',
                  hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Color(0xFF94A3B8)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildGroup(
                '🏦 Commercial Banks',
                StorageService.pakistanBanks
                    .where((b) => b.category == 'bank' && b.name.toLowerCase().contains(_searchQuery))
                    .toList()),
            _buildGroup(
                '📱 Digital Wallets',
                StorageService.pakistanBanks
                    .where((b) => b.category == 'wallet' && b.name.toLowerCase().contains(_searchQuery))
                    .toList()),
            _buildGroup(
                '⚡ Raast ID',
                StorageService.pakistanBanks
                    .where((b) => b.category == 'raast' && b.name.toLowerCase().contains(_searchQuery))
                    .toList()),
            _buildGroup(
                '💼 Microfinance Banks',
                StorageService.pakistanBanks
                    .where((b) => b.category == 'microfinance' && b.name.toLowerCase().contains(_searchQuery))
                    .toList()),
          ],
        ),
      );
    }

    // Step 2: Fill Details Form
    final color = _parseColor(_selectedBank!.primaryColor);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () {
            if (isEditing) {
              Navigator.pop(context);
            } else {
              setState(() {
                _selectedBank = null;
              });
            }
          },
        ),
        title: Text(
          isEditing ? 'Edit Profile' : 'Fill Details',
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
          children: [
            // Branded Top Row
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.85), color],
                ),
              ),
              child: Row(
                children: [
                  BankLogo(bank: _selectedBank!, size: 44, borderRadius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedBank!.name,
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white),
                        ),
                        Text(
                          _selectedBank!.category.toUpperCase(),
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form Fields
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Account Title *'),
                  const SizedBox(height: 6),
                  TextFormField(
                    initialValue: _title,
                    textCapitalization: TextCapitalization.characters,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    decoration:
                        const InputDecoration(hintText: 'e.g. WAQAR YOUNAS'),
                    validator: (val) => val == null || val.isEmpty
                        ? 'Account title is required'
                        : null,
                    onSaved: (val) => _title = val ?? '',
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Account Number / Mobile Number *'),
                  const SizedBox(height: 6),
                  TextFormField(
                    initialValue: _accountNumber,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      if (_selectedBank!.category == 'wallet' || _selectedBank!.category == 'raast')
                        LengthLimitingTextInputFormatter(11),
                    ],
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                        hintText: _selectedBank!.placeholderAccount ??
                            'e.g. 0300 1234567'),
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Account number is required';
                      }
                      if (_selectedBank!.category == 'wallet' ||
                          _selectedBank!.category == 'raast') {
                        final clean = val.replaceAll(RegExp(r'\s+|-'), '');
                        if (!RegExp(r'^03\d{9}$').hasMatch(clean)) {
                          return 'Must be 11 digits starting with 03';
                        }
                      }
                      return null;
                    },
                    onSaved: (val) {
                      if (val != null) {
                        _accountNumber = val.replaceAll(RegExp(r'\s+|-'), '');
                      } else {
                        _accountNumber = '';
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_selectedBank!.category == 'bank') ...[
                    _buildLabel('IBAN (Optional)'),
                    const SizedBox(height: 6),
                    TextFormField(
                      initialValue: _iban,
                      textCapitalization: TextCapitalization.characters,
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                          hintText: 'e.g. PK12 ABCD 0001 2345 6789 01'),
                      onSaved: (val) => _iban = val ?? '',
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildLabel('Nickname / Label'),
                  const SizedBox(height: 6),
                  TextFormField(
                    initialValue: _nickname,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                        hintText: 'e.g. Salary, Freelance, Mobile'),
                    onSaved: (val) => _nickname = val ?? '',
                  ),
                  const SizedBox(height: 24),
                  _buildLabel('Card Theme (Optional)'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _premiumThemes.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final theme = _premiumThemes[index];
                        final isSelected =
                            (_customTheme ?? '') == theme['value'];
                        final isDefault = theme['value'] == '';

                        List<Color> colors;
                        if (isDefault) {
                          colors = [
                            const Color(0xFFE2E8F0),
                            const Color(0xFFF1F5F9)
                          ];
                        } else {
                          final hexes = theme['value']!.split(',');
                          colors = [
                            _parseColor(hexes[0]),
                            _parseColor(hexes[1]),
                          ];
                        }

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _customTheme = isDefault ? null : theme['value'];
                            });
                          },
                          child: Container(
                            width: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: colors,
                              ),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF6C5CE7)
                                    : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF6C5CE7)
                                            .withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      )
                                    ]
                                  : null,
                            ),
                            child: isDefault
                                ? const Icon(Icons.block,
                                    color: Color(0xFF94A3B8), size: 20)
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _saveProfile,
                      icon: const Icon(Icons.qr_code, color: Colors.white),
                      label: Text(
                        isEditing ? 'Save Changes' : 'Generate Profile QR',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C5CE7),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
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

  Widget _buildGroup(String title, List<BankInfo> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF94A3B8),
                letterSpacing: 0.5),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
            itemBuilder: (context, index) {
              final bank = items[index];
              return ListTile(
                leading: BankLogo(bank: bank, size: 36),
                title: Text(
                  bank.name,
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: const Color(0xFF0F172A)),
                ),
                trailing: const Icon(Icons.chevron_right,
                    color: Color(0xFFCBD5E1), size: 18),
                onTap: () {
                  setState(() {
                    _selectedBank = bank;
                    _nickname = bank.name;
                  });
                },
              );
            },
          ),
        ),
      ],
    ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF64748B)),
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
