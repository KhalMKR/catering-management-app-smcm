class MenuItem {
  final String id;
  final String name;
  final String? category;
  final double basePrice;
  final bool isAvailable;

  MenuItem({
    required this.id,
    required this.name,
    this.category,
    required this.basePrice,
    required this.isAvailable,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      basePrice: (json['base_price'] as num).toDouble(),
      isAvailable: json['is_available'] ?? true,
    );
  }
}
