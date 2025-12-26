// Booking model used across the app. Keep fields optional where appropriate
class Booking {
  final String? id;
  final String clientId;
  final String eventName;
  final String eventDate;
  final String eventTime;
  final String eventType;
  final double totalPrice;
  final String status;
  final int? paxCount;
  final bool? isFullDay;
  final String? eventLocation;
  final String? createdByUid;

  Booking({
    this.id,
    required this.clientId,
    this.eventName = '',
    required this.eventDate,
    this.eventTime = '',
    this.eventType = '',
    required this.totalPrice,
    this.status = 'pending',
    this.paxCount,
    this.isFullDay,
    this.eventLocation,
    this.createdByUid,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String?,
      clientId: json['client_id'] ?? json['clientId'] ?? '',
      eventName: json['event_name'] ?? json['eventName'] ?? '',
      eventDate: json['event_date'] ?? json['eventDate'] ?? '',
      eventTime: json['event_time'] ?? json['eventTime'] ?? '',
      eventType: json['event_type'] ?? json['eventType'] ?? '',
      totalPrice: (json['total_price'] is num) ? (json['total_price'] as num).toDouble() : ((json['totalPrice'] is num) ? (json['totalPrice'] as num).toDouble() : 0.0),
      status: json['status'] ?? 'pending',
      paxCount: json['pax_count'] is int ? json['pax_count'] as int : (json['pax_count'] is num ? (json['pax_count'] as num).toInt() : null),
      isFullDay: json['is_full_day'] as bool?,
      eventLocation: json['event_location'] ?? json['eventLocation'] as String?,
      createdByUid: json['created_by_uid'] ?? json['createdByUid'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'client_id': clientId,
      if (eventName.isNotEmpty) 'event_name': eventName,
      'event_date': eventDate,
      if (eventTime.isNotEmpty) 'event_time': eventTime,
      if (eventType.isNotEmpty) 'event_type': eventType,
      'total_price': totalPrice,
      'status': status,
      if (paxCount != null) 'pax_count': paxCount,
      if (isFullDay != null) 'is_full_day': isFullDay,
      if (eventLocation != null) 'event_location': eventLocation,
      if (createdByUid != null) 'created_by_uid': createdByUid,
    };
  }
}
