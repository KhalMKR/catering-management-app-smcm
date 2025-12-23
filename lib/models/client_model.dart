import 'package:logger/logger.dart';

// Initialize professional logger
final logger = Logger(
  printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
);

class Client {
  final String id;
  final String name;
  final String phoneNo; // Matches 'phone_no'
  final String? email;
  final String? address;
  final bool isVip; // Matches 'is_vip'
  final String? allergens;
  final List<String> preferences; // JSONB list
  final String? createdByUid; // Matches 'created_by_uid'

  Client({
    required this.id,
    required this.name,
    required this.phoneNo,
    this.email,
    this.address,
    this.isVip = false,
    this.allergens,
    this.preferences = const [],
    this.createdByUid,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    try {
      final prefs = json['preferences'];
      List<String> preferencesList = [];

      if (prefs != null) {
        if (prefs is List) {
          preferencesList = List<String>.from(prefs);
        } else if (prefs is String) {
          preferencesList = (prefs as String)
              .split(',')
              .map((e) => e.trim())
              .toList();
        }
      }

      return Client(
        id: json['id'],
        name: json['name'],
        phoneNo: json['phone_no'],
        email: json['email'],
        address: json['address'],
        isVip: json['is_vip'] ?? false,
        allergens: json['allergens'],
        preferences: preferencesList,
        createdByUid: json['created_by_uid'],
      );
    } catch (e, stackTrace) {
      logger.e("Error parsing Client object", error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone_no': phoneNo,
      'email': email,
      'address': address,
      'is_vip': isVip,
      'allergens': allergens,
      'preferences': preferences,
      'created_by_uid': createdByUid,
    };
  }
}
