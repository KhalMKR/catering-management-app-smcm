import '../models/client_model.dart';
import '../models/booking_model.dart';
import '../models/booking_item_model.dart';
import 'supabase_service.dart';

class DatabaseService {
  final _db = SupabaseService.client;

  // --- CLIENT LOGIC ---

  // Fetch all clients sorted by name for the dropdowns
  Future<List<Client>> getClients() async {
    final response = await _db.from('clients').select().order('name');
    return (response as List).map((json) => Client.fromJson(json)).toList();
  }

  // Returns true if Puan Azlin has space (less than 2 bookings)
  Future<bool> checkDateAvailability(String date) async {
    final response = await _db
        .from('bookings')
        .select('id')
        .eq('event_date', date);

    return response.length < 2;
  }

  Future<void> createFullBooking({
    required Map<String, dynamic> bookingData,
    required List<Map<String, dynamic>> items,
  }) async {
    // 1. Insert the main booking record
    final bookingResponse = await _db
        .from('bookings')
        .insert(bookingData)
        .select()
        .single();

    final String newBookingId = bookingResponse['id'];

    // 2. Prepare the items with the new booking ID
    final itemsToInsert = items.map((item) {
      return {...item, 'booking_id': newBookingId};
    }).toList();

    // 3. Bulk insert the food items and allergies
    await _db.from('booking_items').insert(itemsToInsert);
  }

  // Get all food items and allergies for a specific booking
  Future<List<BookingItem>> getBookingDetails(String bookingId) async {
    final response = await _db
        .from('booking_items')
        .select()
        .eq('booking_id', bookingId);

    return (response as List)
        .map((json) => BookingItem.fromJson(json))
        .toList();
  }
}
