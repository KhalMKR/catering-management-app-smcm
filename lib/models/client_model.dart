import 'package:logger/logger.dart';

// Initialize professional logger
final logger = Logger(
  printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
);

class Client {
  final String id;
  final String name;
  final String phoneNo;
  final String? email;
  final String? address;
  final bool isVip;
  final String? allergens;
  final String? createdByUid;

  Client({
    required this.id,
    required this.name,
    required this.phoneNo,
    this.email,
    this.address,
    this.isVip = false,
    this.allergens,
    this.createdByUid,
  });

  Client copyWith({
    String? id,
    String? name,
    String? phoneNo,
    String? email,
    String? address,
    bool? isVip,
    String? allergens,
    String? createdByUid,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNo: phoneNo ?? this.phoneNo,
      email: email ?? this.email,
      address: address ?? this.address,
      isVip: isVip ?? this.isVip,
      allergens: allergens ?? this.allergens,
      createdByUid: createdByUid ?? this.createdByUid,
    );
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    try {
      return Client(
        id: json['id'],
        name: json['name'],
        phoneNo: json['phone_no'],
        email: json['email'],
        address: json['address'],
        isVip: json['is_vip'] ?? false,
        allergens: json['allergens'],
        createdByUid: json['created_by_uid'],
      );
    } catch (e, stackTrace) {
      logger.e("Error parsing Client object", error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_no': phoneNo,
      'email': email,
      'address': address,
      'is_vip': isVip,
      'allergens': allergens,
      'created_by_uid': createdByUid,
    };
  }
}
