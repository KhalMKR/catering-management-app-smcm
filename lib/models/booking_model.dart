class Booking {
  final String id;
  final String clientId;
  final String eventDate; // Using String for 'date' type
  final String eventTime; // Using String for 'time' type
  final int paxCount;
  final String status;
  final double totalPrice;
  final bool isFullDay;
  final String eventLocation;
  final String createdByUid;

  Booking({
    required this.id,
    required this.clientId,
    required this.eventDate,
    required this.eventTime,
    required this.paxCount,
    required this.status,
    required this.totalPrice,
    required this.isFullDay,
    required this.eventLocation,
    required this.createdByUid,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      clientId: json['client_id'],
      eventDate: json['event_date'],
      eventTime: json['event_time'],
      paxCount: json['pax_count'] ?? 0,
      status: json['status'] ?? 'pending',
      totalPrice: (json['total_price'] as num).toDouble(),
      isFullDay: json['is_full_day'] ?? false,
      eventLocation: json['event_location'] ?? '',
      createdByUid: json['created_by_uid'] ?? '',
    );
  }
}
