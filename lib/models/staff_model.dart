import 'package:logger/logger.dart';

final logger = Logger(
  printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
);

class Staff {
  final String id;
  final String name;
  final String phoneNo;
  final String? email;
  final String? createdByUid;

  Staff({
    required this.id,
    required this.name,
    required this.phoneNo,
    this.email,
    this.createdByUid,
  });

  Staff copyWith({
    String? id,
    String? name,
    String? phoneNo,
    String? email,
    String? createdByUid,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNo: phoneNo ?? this.phoneNo,
      email: email ?? this.email,
      createdByUid: createdByUid ?? this.createdByUid,
    );
  }

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phoneNo: json['phone_no'] ?? '',
      email: json['email'],
      createdByUid: json['created_by_uid'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_no': phoneNo,
      'email': email,
      'created_by_uid': createdByUid,
    };
  }
}
