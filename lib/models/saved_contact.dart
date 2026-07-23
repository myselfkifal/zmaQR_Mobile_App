class ContactPaymentProfile {
  final String bankId;
  final String accountTitle;
  final String accountNumber;
  final String? iban;

  ContactPaymentProfile({
    required this.bankId,
    required this.accountTitle,
    required this.accountNumber,
    this.iban,
  });

  Map<String, dynamic> toJson() => {
        'bankId': bankId,
        'accountTitle': accountTitle,
        'accountNumber': accountNumber,
        'iban': iban,
      };

  factory ContactPaymentProfile.fromJson(Map<String, dynamic> json) =>
      ContactPaymentProfile(
        bankId: json['bankId'] ?? '',
        accountTitle: json['accountTitle'] ?? '',
        accountNumber: json['accountNumber'] ?? '',
        iban: json['iban'],
      );
}

class SavedContact {
  final String id;
  final String name;
  final String handle;
  final List<ContactPaymentProfile> profiles;
  final int savedAt;

  SavedContact({
    required this.id,
    required this.name,
    required this.handle,
    required this.profiles,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'handle': handle,
        'profiles': profiles.map((p) => p.toJson()).toList(),
        'savedAt': savedAt,
      };

  factory SavedContact.fromJson(Map<String, dynamic> json) => SavedContact(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        handle: json['handle'] ?? '',
        profiles: (json['profiles'] as List?)
                ?.map((p) => ContactPaymentProfile.fromJson(p))
                .toList() ??
            [],
        savedAt: json['savedAt'] ?? DateTime.now().millisecondsSinceEpoch,
      );
}
