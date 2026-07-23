class SavedContact {
  final String id;
  final String name;
  final String bankId;
  final String accountTitle;
  final String accountNumber;
  final String? iban;
  final int savedAt;

  SavedContact({
    required this.id,
    required this.name,
    required this.bankId,
    required this.accountTitle,
    required this.accountNumber,
    this.iban,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'bankId': bankId,
      'accountTitle': accountTitle,
      'accountNumber': accountNumber,
      'iban': iban,
      'savedAt': savedAt,
    };
  }

  factory SavedContact.fromJson(Map<String, dynamic> json) {
    return SavedContact(
      id: json['id'],
      name: json['name'],
      bankId: json['bankId'],
      accountTitle: json['accountTitle'],
      accountNumber: json['accountNumber'],
      iban: json['iban'],
      savedAt: json['savedAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}
