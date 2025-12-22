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
  final String? address; //
  final bool isVip; // Matches 'is_vip'
  final String? createdByUid; // Matches 'created_by_uid'

  Client({
    required this.id,
    required this.name,
    required this.phoneNo,
    this.email,
    this.address,
    this.isVip = false,
    this.createdByUid,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    try {
      return Client(
        id: json['id'],
        name: json['name'],
        phoneNo: json['phone_no'], //
        email: json['email'],
        address: json['address'], //
        isVip: json['is_vip'] ?? false, //
        createdByUid: json['created_by_uid'], //
      );
    } catch (e, stackTrace) {
      // Professional logging for debugging production issues
      logger.e("Error parsing Client object", error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone_no': phoneNo, //
      'email': email,
      'address': address, //
      'is_vip': isVip, //
      'created_by_uid': createdByUid, //
    };
  }
}
