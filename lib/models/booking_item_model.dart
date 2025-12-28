class BookingItem {
  final String? id;
  final String? bookingId;
  final String? menuItemsId; // Nullable to allow creating without pre-selecting
  final int quantity;
  final List<dynamic>? allergyNotes;
  final String? customItemName; // For new menu items created during booking

  BookingItem({
    this.id,
    this.bookingId,
    this.menuItemsId,
    required this.quantity,
    this.allergyNotes,
    this.customItemName,
  });

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    return BookingItem(
      id: json['id'],
      bookingId: json['booking_id'],
      menuItemsId: json['menu_items_id'],
      quantity: json['quantity'] ?? 1,
      allergyNotes: json['allergy_notes'],
      customItemName: json['custom_item_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (bookingId != null) 'booking_id': bookingId,
      if (menuItemsId != null) 'menu_items_id': menuItemsId,
      'quantity': quantity,
      if (allergyNotes != null) 'allergy_notes': allergyNotes,
      if (customItemName != null) 'custom_item_name': customItemName,
    };
  }
}
