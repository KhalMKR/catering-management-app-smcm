class UserModel {
  final String userId; // Matches 'user_id' in Supabase
  final String fullName; // Matches 'full_name' in Supabase
  final String? avatarUrl; // Matches 'avatar_url' in Supabase
  final DateTime? createdAt; // Matches 'created_at' in Supabase

  UserModel({
    required this.userId,
    required this.fullName,
    this.avatarUrl,
    this.createdAt,
  });

  // Factory to convert Supabase JSON to our Dart object
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'], //
      fullName: json['full_name'] ?? 'Admin User', //
      avatarUrl: json['avatar_url'], //
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null, //
    );
  }

  // Convert our object back to JSON for saving to Supabase
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId, //
      'full_name': fullName, //
      'avatar_url': avatarUrl, //
      // created_at is usually handled automatically by Supabase
    };
  }
}
