import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/payment_profile.dart';
import '../models/saved_contact.dart';

class StorageService {
  static const String _profilesKey = 'zmaqr_profiles_v5';
  static const String _sessionKey = 'zmaqr_session_v2';
  static const String _pinKey = 'zmaqr_pin';
  static const String _pinEnabledKey = 'zmaqr_pin_enabled';
  static const String _contactsKey = 'zmaqr_contacts_v1';

  // ─── Pakistani Banks & Wallets ──────────────────────────────────
  static const List<BankInfo> pakistanBanks = [
    BankInfo(
        id: 'hbl',
        name: 'Habib Bank Limited',
        shortName: 'HBL',
        category: 'bank',
        primaryColor: '#00835d',
        accentGradient: 'linear-gradient(135deg, #00a877 0%, #005f43 100%)',
        logoPath: 'assets/bank-logos/hbl.png',
        ibanPrefix: 'HABB',
        placeholderAccount: '00427901847103',
        appUrl: 'https://www.hbl.com'),
    BankInfo(
        id: 'meezan',
        name: 'Meezan Bank',
        shortName: 'Meezan',
        category: 'bank',
        primaryColor: '#6c2584',
        accentGradient: 'linear-gradient(135deg, #7c2e98 0%, #4a0a5e 100%)',
        logoPath: 'assets/bank-logos/meezan.png',
        ibanPrefix: 'MEZN',
        placeholderAccount: '01010102983741',
        appUrl: 'https://www.meezanbank.com'),
    BankInfo(
        id: 'ubl',
        name: 'United Bank Limited',
        shortName: 'UBL',
        category: 'bank',
        primaryColor: '#0066c2',
        accentGradient: 'linear-gradient(135deg, #0080e0 0%, #003d75 100%)',
        logoPath: 'assets/bank-logos/ubl.png',
        ibanPrefix: 'UNIL',
        placeholderAccount: '02819481729412',
        appUrl: 'https://www.ubl.com.pk'),
    BankInfo(
        id: 'alfalah',
        name: 'Bank Alfalah',
        shortName: 'Alfalah',
        category: 'bank',
        primaryColor: '#c8102e',
        accentGradient: 'linear-gradient(135deg, #e01a38 0%, #88071a 100%)',
        logoPath: 'assets/bank-logos/alfalah.png',
        ibanPrefix: 'ALFH',
        placeholderAccount: '55125001948201',
        appUrl: 'https://www.bankalfalah.com'),
    BankInfo(
        id: 'mcb',
        name: 'MCB Bank',
        shortName: 'MCB',
        category: 'bank',
        primaryColor: '#e31b23',
        accentGradient: 'linear-gradient(135deg, #f02830 0%, #880005 100%)',
        logoPath: 'assets/bank-logos/mcb.png',
        ibanPrefix: 'MUCB',
        placeholderAccount: '08392019482910',
        appUrl: 'https://www.mcb.com.pk'),
    BankInfo(
        id: 'standard_chartered',
        name: 'Standard Chartered',
        shortName: 'SC Bank',
        category: 'bank',
        primaryColor: '#0070c0',
        accentGradient: 'linear-gradient(135deg, #0070c0 0%, #003a70 100%)',
        logoPath: 'assets/bank-logos/standard_chartered.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.sc.com/pk'),
    BankInfo(
        id: 'nbp',
        name: 'National Bank of Pakistan',
        shortName: 'NBP',
        category: 'bank',
        primaryColor: '#006633',
        accentGradient: 'linear-gradient(135deg, #009944 0%, #004d1a 100%)',
        logoPath: 'assets/bank-logos/nbp.png',
        ibanPrefix: 'NBPA',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.nbp.com.pk'),
    BankInfo(
        id: 'faysal_bank',
        name: 'Faysal Bank',
        shortName: 'Faysal',
        category: 'bank',
        primaryColor: '#c8a000',
        accentGradient: 'linear-gradient(135deg, #d4af37 0%, #8b6914 100%)',
        logoPath: 'assets/bank-logos/faysal_bank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.faysalbank.com'),
    BankInfo(
        id: 'askari',
        name: 'Askari Bank',
        shortName: 'Askari',
        category: 'bank',
        primaryColor: '#003087',
        accentGradient: 'linear-gradient(135deg, #0040b0 0%, #001855 100%)',
        logoPath: 'assets/bank-logos/askari.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.askaribank.com.pk'),
    BankInfo(
        id: 'bank_of_punjab',
        name: 'Bank of Punjab',
        shortName: 'BOP',
        category: 'bank',
        primaryColor: '#0050a0',
        accentGradient: 'linear-gradient(135deg, #0060c0 0%, #002855 100%)',
        logoPath: 'assets/bank-logos/bank_of_punjab.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.bop.com.pk'),
    BankInfo(
        id: 'jsbank',
        name: 'JS Bank',
        shortName: 'JS Bank',
        category: 'bank',
        primaryColor: '#e05000',
        accentGradient: 'linear-gradient(135deg, #f06000 0%, #802800 100%)',
        logoPath: 'assets/bank-logos/jsbank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.jsbl.com'),
    BankInfo(
        id: 'allied_bank',
        name: 'Allied Bank',
        shortName: 'ABL',
        category: 'bank',
        primaryColor: '#f05000',
        accentGradient: 'linear-gradient(135deg, #f06000 0%, #802800 100%)',
        logoPath: 'assets/bank-logos/allied_bank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.abl.com'),
    BankInfo(
        id: 'jazzcash',
        name: 'JazzCash',
        shortName: 'JazzCash',
        category: 'wallet',
        primaryColor: '#ED1C24',
        accentGradient: 'linear-gradient(135deg, #ED1C24 0%, #A60F16 100%)',
        logoPath: 'assets/bank-logos/jazzcash.png',
        placeholderAccount: '03121234567',
        appUrl: 'https://www.jazzcash.com.pk'),
    BankInfo(
        id: 'easypaisa',
        name: 'Easypaisa',
        shortName: 'Easypaisa',
        category: 'wallet',
        primaryColor: '#00a859',
        accentGradient: 'linear-gradient(135deg, #00c86b 0%, #006636 100%)',
        logoPath: 'assets/bank-logos/easypaisa.png',
        placeholderAccount: '03001234567',
        appUrl: 'https://www.easypaisa.com.pk'),
    BankInfo(
        id: 'sadapay',
        name: 'SadaPay',
        shortName: 'SadaPay',
        category: 'wallet',
        primaryColor: '#1db954',
        accentGradient: 'linear-gradient(135deg, #1db954 0%, #116930 100%)',
        logoPath: 'assets/bank-logos/sadapay.png',
        placeholderAccount: '03009876543',
        appUrl: 'https://www.sadapay.pk'),
    BankInfo(
        id: 'nayapay',
        name: 'NayaPay',
        shortName: 'NayaPay',
        category: 'wallet',
        primaryColor: '#ff5722',
        accentGradient: 'linear-gradient(135deg, #ff7043 0%, #bf360c 100%)',
        logoPath: 'assets/bank-logos/nayapay.png',
        placeholderAccount: '03331234567',
        appUrl: 'https://www.nayapay.com'),
    BankInfo(
        id: 'raast',
        name: 'Raast ID',
        shortName: 'Raast',
        category: 'raast',
        primaryColor: '#005030',
        accentGradient: 'linear-gradient(135deg, #006040 0%, #d4af37 100%)',
        logoPath: 'assets/bank-logos/Raast.png',
        placeholderAccount: '03001234567',
        appUrl: 'https://www.raast.com.pk'),
    BankInfo(
        id: 'dubai_islamic',
        name: 'Dubai Islamic Bank',
        shortName: 'DIB',
        category: 'bank',
        primaryColor: '#7c623d',
        accentGradient: 'linear-gradient(135deg, #7c623d 0%, #a28965 100%)',
        logoPath: 'assets/bank-logos/dubai_islamic.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.dibpak.com'),
    BankInfo(
        id: 'summit_bank',
        name: 'Summit Bank',
        shortName: 'Summit',
        category: 'bank',
        primaryColor: '#d6221c',
        accentGradient: 'linear-gradient(135deg, #d6221c 0%, #ee5c56 100%)',
        logoPath: 'assets/bank-logos/summit_bank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.summitbank.com.pk'),
    BankInfo(
        id: 'first_women_bank',
        name: 'First Women Bank',
        shortName: 'FWBL',
        category: 'bank',
        primaryColor: '#800000',
        accentGradient: 'linear-gradient(135deg, #800000 0%, #a52a2a 100%)',
        logoPath: 'assets/bank-logos/first_women_bank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.fwbl.com.pk'),
    BankInfo(
        id: 'habib_metro',
        name: 'Habib Metropolitan Bank',
        shortName: 'Metro',
        category: 'bank',
        primaryColor: '#004b87',
        accentGradient: 'linear-gradient(135deg, #004b87 0%, #002244 100%)',
        logoPath: 'assets/bank-logos/Habib metro.jpg',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.habibmetro.com'),
    BankInfo(
        id: 'soneri',
        name: 'Soneri Bank',
        shortName: 'Soneri',
        category: 'bank',
        primaryColor: '#005a36',
        accentGradient: 'linear-gradient(135deg, #005a36 0%, #d4af37 100%)',
        logoPath: 'assets/bank-logos/Soneri bank.jpg',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.soneribank.com'),
    BankInfo(
        id: 'bank_islami',
        name: 'BankIslami Pakistan',
        shortName: 'Islami',
        category: 'bank',
        primaryColor: '#8c1d40',
        accentGradient: 'linear-gradient(135deg, #8c1d40 0%, #5c1028 100%)',
        logoPath: 'assets/bank-logos/bank islami.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.bankislami.com.pk'),
    BankInfo(
        id: 'al_baraka',
        name: 'Al Baraka Bank',
        shortName: 'Al Baraka',
        category: 'bank',
        primaryColor: '#8a704c',
        accentGradient: 'linear-gradient(135deg, #8a704c 0%, #5c4830 100%)',
        logoPath: 'assets/bank-logos/al baraka bank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.albaraka.com.pk'),
    BankInfo(
        id: 'samba',
        name: 'Samba Bank',
        shortName: 'Samba',
        category: 'bank',
        primaryColor: '#002f6c',
        accentGradient: 'linear-gradient(135deg, #002f6c 0%, #00122c 100%)',
        logoPath: 'assets/bank-logos/samba bank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.samba.com.pk'),
    BankInfo(
        id: 'sindh_bank',
        name: 'Sindh Bank',
        shortName: 'Sindh',
        category: 'bank',
        primaryColor: '#0c5c36',
        accentGradient: 'linear-gradient(135deg, #0c5c36 0%, #06341d 100%)',
        logoPath: 'assets/bank-logos/sindh bank.webp',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.sindhbank.com.pk'),
    BankInfo(
        id: 'ubank',
        name: 'U Microfinance Bank',
        shortName: 'U Bank',
        category: 'microfinance',
        primaryColor: '#f26522',
        accentGradient: 'linear-gradient(135deg, #f26522 0%, #b83f0f 100%)',
        logoPath: 'assets/bank-logos/ubank.jpg',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.ubank.com.pk'),
    BankInfo(
        id: 'khushhali',
        name: 'Khushhali Microfinance Bank',
        shortName: 'Khushhali',
        category: 'microfinance',
        primaryColor: '#007a3d',
        accentGradient: 'linear-gradient(135deg, #007a3d 0%, #004d26 100%)',
        logoPath: 'assets/bank-logos/Khushhali Microfinance Bank.png',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.khushhalibank.com.pk'),
    BankInfo(
        id: 'apna_microfinance',
        name: 'Apna Microfinance Bank',
        shortName: 'Apna',
        category: 'microfinance',
        primaryColor: '#005e82',
        accentGradient: 'linear-gradient(135deg, #005e82 0%, #003a52 100%)',
        logoPath: 'assets/bank-logos/Apna Microfinance Bank.jpg',
        placeholderAccount: '01234567890123',
        appUrl: 'https://www.apnabank.com.pk')
  ];

  static BankInfo getBankById(String id) {
    return pakistanBanks.firstWhere((b) => b.id == id,
        orElse: () => pakistanBanks[0]);
  }

  // ─── Default Demo Seed ──────────────────────────────────────────
  static final List<PaymentProfile> seedProfiles = [];

  // ─── Profile Storage ────────────────────────────────────────────
  static Future<List<PaymentProfile>> loadProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_profilesKey);
    if (raw == null) {
      // Save seed default
      await saveProfiles(seedProfiles);
      return seedProfiles;
    }
    try {
      final List<dynamic> decoded = json.decode(raw);
      return decoded.map((item) => PaymentProfile.fromMap(item)).toList();
    } catch (_) {
      return seedProfiles;
    }
  }

  static Future<void> saveProfiles(List<PaymentProfile> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(list.map((p) => p.toMap()).toList());
    await prefs.setString(_profilesKey, encoded);
  }

  // ─── Auth Session Storage ───────────────────────────────────────
  static Future<AppUser?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    try {
      return AppUser.fromMap(json.decode(raw));
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, json.encode(user.toMap()));
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  // ─── Contacts Storage ───────────────────────────────────────────
  static Future<List<SavedContact>> loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_contactsKey);
    if (raw == null) return [];
    try {
      final List<dynamic> decoded = json.decode(raw);
      return decoded.map((item) => SavedContact.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveContact(SavedContact contact) async {
    final contacts = await loadContacts();
    // Remove if exists to update
    contacts.removeWhere((c) => c.id == contact.id);
    contacts.insert(0, contact); // Add to top
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _contactsKey, json.encode(contacts.map((c) => c.toJson()).toList()));
  }

  static Future<void> deleteContact(String id) async {
    final contacts = await loadContacts();
    contacts.removeWhere((c) => c.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _contactsKey, json.encode(contacts.map((c) => c.toJson()).toList()));
  }

  // ─── Security Options ───────────────────────────────────────────
  static Future<bool> isPinEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pinEnabledKey) ?? false;
  }

  static Future<void> setPinEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pinEnabledKey, enabled);
  }

  static Future<String> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey) ?? '1234';
  }

  static Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  static Future<void> resetApp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ─── QR Payload Generator ───────────────────────────────────────
  static String generateSinglePayload(PaymentProfile p) {
    final bank = getBankById(p.bankId);
    return 'ZmaQR Payment Profile\n'
        'Name: ${p.accountTitle}\n'
        'Bank/Wallet: ${bank.name}\n'
        'Account/IBAN: ${p.iban ?? p.accountNumber}';
  }

  static String generateUnifiedPayload(
      AppUser user, List<PaymentProfile> profiles) {
    final payload = {
      'zmaqr': 'v1',
      'u': {'n': user.name, 'h': user.handle},
      'p': profiles
          .map((p) => {
                'b': p.bankId,
                't': p.accountTitle,
                'a': p.accountNumber,
                'i': p.iban
              })
          .toList(),
    };
    return json.encode(payload);
  }
}
