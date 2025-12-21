class BookingItem {
  final String id;
  final String bookingId;
  final String menuItemsId; // Matches your plural name
  final int quantity;
  final List<dynamic> allergyNotes;

  BookingItem({
    required this.id,
    required this.bookingId,
    required this.menuItemsId,
    required this.quantity,
    required this.allergyNotes,
  });

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    return BookingItem(
      id: json['id'],
      bookingId: json['booking_id'],
      menuItemsId: json['menu_items_id'],
      quantity: json['quantity'] ?? 1,
      allergyNotes: json['allergy_notes'] ?? [],
    );
  }
}
