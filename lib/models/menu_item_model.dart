class MenuItem {
  final String id;
  final String name;
  final double costPrice;
  final double? sellingPrice;
  final bool isAvailable;
  final String? menuImageUrl;
  final String? description;
  final String? cuisine;
  final String? dietaryRequirements;
  final String? category;
  final String? createdByUid;

  MenuItem({
    required this.id,
    required this.name,
    required this.costPrice,
    this.sellingPrice,
    required this.isAvailable,
    this.menuImageUrl,
    this.description,
    this.cuisine,
    this.dietaryRequirements,
    this.category,
    this.createdByUid,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    // Handle dietary_requirements as array, cuisine and category as strings
    String? dietaryRequirements;
    if (json['dietary_requirements'] != null) {
      final dietaryData = json['dietary_requirements'];
      dietaryRequirements = dietaryData is List && dietaryData.isNotEmpty
          ? dietaryData[0]
          : dietaryData is String
          ? dietaryData
          : null;
    }

    return MenuItem(
      id: json['id'],
      name: json['name'],
      costPrice: (json['cost_price'] as num).toDouble(),
      sellingPrice: json['selling_price'] != null
          ? (json['selling_price'] as num).toDouble()
          : null,
      isAvailable: json['is_available'] ?? true,
      menuImageUrl: json['menu_image_url'],
      description: json['description'],
      cuisine: json['cuisine'],
      dietaryRequirements: dietaryRequirements,
      category: json['category'],
      createdByUid: json['created_by_uid'],
    );
  }
}
