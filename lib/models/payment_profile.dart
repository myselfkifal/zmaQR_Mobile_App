class BankInfo {
  final String id;
  final String name;
  final String shortName;
  final String category; // bank, wallet, microfinance, raast
  final String primaryColor;
  final String accentGradient;
  final String? logoPath;
  final String? ibanPrefix;
  final String? placeholderAccount;
  final String? appUrl;

  const BankInfo({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.primaryColor,
    required this.accentGradient,
    this.logoPath,
    this.ibanPrefix,
    this.placeholderAccount,
    this.appUrl,
  });
}

class PaymentProfile {
  final String id;
  final String nickname;
  final String bankId;
  final String accountTitle;
  final String accountNumber;
  final String? iban;
  final String profileType; // personal, business
  final bool isDefault;
  final String? customTheme;
  final int createdAt;
  final int updatedAt;

  PaymentProfile({
    required this.id,
    required this.nickname,
    required this.bankId,
    required this.accountTitle,
    required this.accountNumber,
    this.iban,
    required this.profileType,
    required this.isDefault,
    this.customTheme,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nickname': nickname,
      'bankId': bankId,
      'accountTitle': accountTitle,
      'accountNumber': accountNumber,
      'iban': iban,
      'profileType': profileType,
      'isDefault': isDefault ? 1 : 0,
      'customTheme': customTheme,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory PaymentProfile.fromMap(Map<String, dynamic> map) {
    return PaymentProfile(
      id: map['id'] ?? '',
      nickname: map['nickname'] ?? '',
      bankId: map['bankId'] ?? '',
      accountTitle: map['accountTitle'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      iban: map['iban'],
      profileType: map['profileType'] ?? 'personal',
      isDefault: map['isDefault'] == 1 || map['isDefault'] == true,
      customTheme: map['customTheme'],
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      updatedAt: map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  PaymentProfile copyWith({
    String? nickname,
    String? accountTitle,
    String? accountNumber,
    String? iban,
    String? profileType,
    bool? isDefault,
    String? customTheme,
  }) {
    return PaymentProfile(
      id: id,
      nickname: nickname ?? this.nickname,
      bankId: bankId,
      accountTitle: accountTitle ?? this.accountTitle,
      accountNumber: accountNumber ?? this.accountNumber,
      iban: iban ?? this.iban,
      profileType: profileType ?? this.profileType,
      isDefault: isDefault ?? this.isDefault,
      customTheme: customTheme ?? this.customTheme,
      createdAt: createdAt,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class AppUser {
  final String name;
  final String handle;
  final String email;
  final String? phone;
  final String? avatarBase64;
  final String? password;
  final bool isVerified;

  AppUser({
    required this.name,
    required this.handle,
    required this.email,
    this.phone,
    this.avatarBase64,
    this.password,
    required this.isVerified,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'handle': handle,
      'email': email,
      'phone': phone,
      'avatarBase64': avatarBase64,
      'password': password,
      'isVerified': isVerified ? 1 : 0,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      name: map['name'] ?? '',
      handle: map['handle'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      avatarBase64: map['avatarBase64'],
      password: map['password'],
      isVerified: map['isVerified'] == 1 || map['isVerified'] == true,
    );
  }

  AppUser copyWith({
    String? name,
    String? handle,
    String? email,
    String? phone,
    String? avatarBase64,
    String? password,
    bool? isVerified,
  }) {
    return AppUser(
      name: name ?? this.name,
      handle: handle ?? this.handle,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarBase64: avatarBase64 ?? this.avatarBase64,
      password: password ?? this.password,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
