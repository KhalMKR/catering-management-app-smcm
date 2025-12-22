import 'package:logger/logger.dart';

// Initialize the logger globally for professional tracking
final logger = Logger(
  printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
);

class Booking {
  final String? id;
  final String clientId;
  final String eventDate;
  final String eventTime;
  final int paxCount;
  final String status;
  final double totalPrice;
  final bool isFullDay;
  final String eventLocation;
  final String? createdByUid; // Matches your updated table column

  Booking({
    this.id,
    required this.clientId,
    required this.eventDate,
    required this.eventTime,
    required this.paxCount,
    this.status = 'Pending',
    required this.totalPrice,
    this.isFullDay = false,
    required this.eventLocation,
    this.createdByUid,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    try {
      // Info level log: Successfully received data
      logger.i("Attempting to parse booking for client: ${json['client_id']}");

      return Booking(
        id: json['id'],
        clientId: json['client_id'], //
        eventDate: json['event_date'],
        eventTime: json['event_time'],
        paxCount: json['pax_count'] ?? 0,
        status: json['status'] ?? 'Pending',
        totalPrice: (json['total_price'] ?? 0).toDouble(),
        isFullDay: json['is_full_day'] ?? false,
        eventLocation: json['event_location'] ?? '',
        createdByUid: json['created_by_uid'], //
      );
    } catch (e, stackTrace) {
      // Error level log: Captures the issue and the trace for debugging
      logger.e(
        "FAILED to parse Booking object",
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    // Debug level log: Tracking data transformation
    logger.d("Converting Booking object to JSON. Owner: $createdByUid");

    return {
      'client_id': clientId,
      'event_date': eventDate,
      'event_time': eventTime,
      'pax_count': paxCount,
      'status': status,
      'total_price': totalPrice,
      'is_full_day': isFullDay,
      'event_location': eventLocation,
      'created_by_uid': createdByUid, //
    };
  }
}
