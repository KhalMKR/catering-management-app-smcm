class Client {
  final String id;
  final String name;
  final String phoneNo; // Matches your screenshot
  final String? email;
  final String? address;
  final bool isVip;
  final String? allergens; // Renamed from 'allergents'
  final Map<String, dynamic>? preferences; // Matches your 'jsonb' column

  Client({
    required this.id,
    required this.name,
    required this.phoneNo,
    this.email,
    this.address,
    required this.isVip,
    this.allergens,
    this.preferences,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      phoneNo: json['phone_no'],
      email: json['email'],
      address: json['address'],
      isVip: json['is_vip'] ?? false,
      allergens: json['allergents'], // Reads from the 'allergents' column
      preferences: json['preferences'],
    );
  }
}