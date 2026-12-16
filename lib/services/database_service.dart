import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';
import '../models/client_model.dart';
import '../models/booking_item_model.dart';
import '../models/booking_model.dart'; // Added this import
import '../models/menu_item_model.dart';
import '../models/staff_model.dart';
import 'supabase_service.dart';

class DatabaseService {
  final _db = SupabaseService.client;
  final _auth = FirebaseAuth.instance;

  // Initialize the logger
  final logger = Logger(
    printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
  );

  // Helper to get current authenticated user ID from Firebase
  String? get currentUserId => _auth.currentUser?.uid;

  // --- CLIENT LOGIC ---

  // Fetch clients created by THIS user, sorted by name
  Future<List<Client>> getClients() async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('clients')
          .select()
          .eq('created_by_uid', currentUserId!) // Security filter
          .order('name');

      logger.i("Fetched ${response.length} clients for user $currentUserId");
      return (response as List).map((json) => Client.fromJson(json)).toList();
    } catch (e) {
      logger.e("Error fetching clients", error: e);
      return [];
    }
  }

  // Fetch a client by phone number (returns null if not found)
  Future<Client?> getClientByPhone(String phoneNo) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('clients')
          .select()
          .eq('created_by_uid', currentUserId!)
          .eq('phone_no', phoneNo)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return Client.fromJson(response);
    } catch (e) {
      logger.e("Error fetching client by phone", error: e);
      return null;
    }
  }

  // Create a new client
  Future<Client> createClient({
    required String name,
    required String phoneNo,
    String? email,
    String? address,
    bool isVip = false,
    String? allergens,
    List<String> preferences = const [],
  }) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final clientData = {
        'name': name,
        'phone_no': phoneNo,
        'email': email,
        'address': address,
        'is_vip': isVip,
        'allergens': allergens,
        'preferences': preferences,
        'created_by_uid': currentUserId,
      };

      // Prevent duplicate-key insertion by checking if a client with the
      // same phone number already exists for this user. If found, return
      // the existing record instead of attempting to insert.
      final existing = await getClientByPhone(phoneNo);
      if (existing != null) {
        logger.w(
          "Client with phone $phoneNo already exists; returning existing client.",
        );
        return existing;
      }

      final response = await _db
          .from('clients')
          .insert(clientData)
          .select()
          .single();

      logger.i("Created client: $name");
      return Client.fromJson(response);
    } catch (e) {
      logger.e("Error creating client", error: e);
      rethrow;
    }
  }

  // Update an existing client
  Future<Client> updateClient({
    required String id,
    required String name,
    required String phoneNo,
    String? email,
    String? address,
    bool isVip = false,
    String? allergens,
    List<String> preferences = const [],
  }) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final clientData = {
        'name': name,
        'phone_no': phoneNo,
        'email': email,
        'address': address,
        'is_vip': isVip,
        'allergens': allergens,
        'preferences': preferences,
      };

      final response = await _db
          .from('clients')
          .update(clientData)
          .eq('id', id)
          .eq('created_by_uid', currentUserId!) // Security check
          .select()
          .single();

      logger.i("Updated client: $name");
      return Client.fromJson(response);
    } catch (e) {
      logger.e("Error updating client", error: e);
      rethrow;
    }
  }

  // --- MENU ITEMS LOGIC ---

  // Fetch all menu items created by the current user
  Future<List<MenuItem>> getMenuItems() async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('menu_items')
          .select()
          .eq('created_by_uid', currentUserId!)
          .order('name');

      logger.i("Fetched ${response.length} menu items");
      return (response as List).map((json) => MenuItem.fromJson(json)).toList();
    } catch (e) {
      logger.e("Error fetching menu items", error: e);
      return [];
    }
  }

  // Fetch menu items by category for the current user
  Future<List<MenuItem>> getMenuItemsByCategory(String category) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('menu_items')
          .select()
          .eq('created_by_uid', currentUserId!)
          .eq('category', category)
          .order('name');

      logger.i("Fetched ${response.length} menu items for category: $category");
      return (response as List).map((json) => MenuItem.fromJson(json)).toList();
    } catch (e) {
      logger.e("Error fetching menu items by category", error: e);
      return [];
    }
  }

  // Create a new menu item
  Future<MenuItem> createMenuItem({
    required String name,
    required double costPrice,
    double? sellingPrice,
    bool isAvailable = true,
    String? menuImageUrl,
    String? description,
    String? cuisine,
    String? dietaryRequirements,
    String? category,
  }) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final itemData = {
        'name': name,
        'cost_price': costPrice,
        'selling_price': sellingPrice,
        'is_available': isAvailable,
        'menu_image_url': menuImageUrl,
        'description': description,
        'cuisine': cuisine,
        'dietary_requirements': dietaryRequirements != null
            ? [dietaryRequirements]
            : null,
        'category': category,
        'created_by_uid': currentUserId,
      };

      final response = await _db
          .from('menu_items')
          .insert(itemData)
          .select()
          .single();

      logger.i("Created menu item: $name");
      return MenuItem.fromJson(response);
    } catch (e) {
      logger.e("Error creating menu item", error: e);
      rethrow;
    }
  }

  // Update an existing menu item
  Future<MenuItem> updateMenuItem({
    required String id,
    required String name,
    required double costPrice,
    double? sellingPrice,
    bool isAvailable = true,
    String? menuImageUrl,
    String? description,
    String? cuisine,
    String? dietaryRequirements,
    String? category,
  }) async {
    try {
      final itemData = {
        'name': name,
        'cost_price': costPrice,
        'selling_price': sellingPrice,
        'is_available': isAvailable,
        'menu_image_url': menuImageUrl,
        'description': description,
        'cuisine': cuisine,
        'dietary_requirements': dietaryRequirements != null
            ? [dietaryRequirements]
            : null,
        'category': category,
      };

      final response = await _db
          .from('menu_items')
          .update(itemData)
          .eq('id', id)
          .select()
          .single();

      logger.i("Updated menu item: $name");
      return MenuItem.fromJson(response);
    } catch (e) {
      logger.e("Error updating menu item", error: e);
      rethrow;
    }
  }

  // Delete a menu item by id
  // Delete a menu item by id.
  // If the item is referenced in booking_items, mark it unavailable instead.
  // Returns true if deleted, false if marked unavailable.
  Future<bool> deleteMenuItem(String id) async {
    try {
      final refs = await _db
          .from('booking_items')
          .select('id')
          .eq('menu_items_id', id)
          .limit(1);

      if (refs is List && refs.isNotEmpty) {
        await _db
            .from('menu_items')
            .update({'is_available': false})
            .eq('id', id);
        logger.w("Menu item $id referenced; marked unavailable instead");
        return false;
      }

      await _db.from('menu_items').delete().eq('id', id);
      logger.i("Deleted menu item: $id");
      return true;
    } catch (e) {
      logger.e("Error deleting menu item", error: e);
      rethrow;
    }
  }

  // --- BOOKING LOGIC ---
  Future<List<Booking>> getBookings() async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('bookings')
          .select()
          .eq('created_by_uid', currentUserId!)
          .order('event_date', ascending: false); // Most recent first

      logger.i("Fetched ${response.length} bookings");
      return (response as List).map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      logger.e("Error fetching bookings", error: e);
      return [];
    }
  }

  // Get bookings for a specific client
  Future<List<Booking>> getBookingsByClient(String clientId) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('bookings')
          .select()
          .eq('client_id', clientId)
          .eq('created_by_uid', currentUserId!)
          .order('event_date', ascending: false); // Most recent first

      logger.i("Fetched ${response.length} bookings for client $clientId");
      return (response as List).map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      logger.e("Error fetching bookings for client $clientId", error: e);
      return [];
    }
  }

  // Returns true if Puan Azlin has space (less than 2 bookings)
  Future<bool> checkDateAvailability(String date) async {
    try {
      final response = await _db
          .from('bookings')
          .select('id')
          .eq('event_date', date)
  // SIMULATED CR-01 — exclude cancelled bookings from daily capacity count
          .neq('status', 'cancelled');

      return response.length < 2;
    } catch (e) {
      logger.e("Error checking availability for $date", error: e);
      return false;
    }
  }

  Future<void> createFullBooking({
    required Map<String, dynamic> bookingData,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      if (currentUserId == null)
        throw Exception("Session expired. Please log in again.");

      // 1. Automatically attach the owner ID
      final Map<String, dynamic> finalBookingData = {
        ...bookingData,
        'created_by_uid': currentUserId,
      };

      logger.d(
        "Starting transaction: Inserting booking for user $currentUserId with ${items.length} items",
      );
      logger.d("Booking data: $finalBookingData");
      logger.d("Items to insert: $items");

      // 2. Insert the main booking record
      final bookingResponse = await _db
          .from('bookings')
          .insert(finalBookingData)
          .select()
          .single();

      final String newBookingId = bookingResponse['id'];
      logger.i("Booking created with ID: $newBookingId");

      // 3. Prepare the items with the new booking ID
      final itemsToInsert = items.map((item) {
        return {...item, 'booking_id': newBookingId};
      }).toList();

      logger.d("Items to insert after adding booking_id: $itemsToInsert");

      // 4. Bulk insert the food items and allergies
      if (itemsToInsert.isNotEmpty) {
        await _db.from('booking_items').insert(itemsToInsert);
        logger.i("${itemsToInsert.length} booking items inserted successfully");
      } else {
        logger.w("No items to insert for booking $newBookingId");
      }

      logger.i(
        "Transaction complete: Booking $newBookingId created with ${items.length} items.",
      );
    } catch (e, stackTrace) {
      logger.e(
        "CRITICAL: Failed to create full booking",
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Get all food items for a specific booking
  Future<List<BookingItem>> getBookingDetails(String bookingId) async {
    try {
      final response = await _db
          .from('booking_items')
          .select()
          .eq('booking_id', bookingId);

      return (response as List)
          .map((json) => BookingItem.fromJson(json))
          .toList();
    } catch (e) {
      logger.e("Error fetching booking details for $bookingId", error: e);
      return [];
    }
  }

  // Update an existing booking record. Returns the updated Booking.
  Future<Booking> updateBooking({
    required String id,
    required Map<String, dynamic> bookingData,
  }) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('bookings')
          .update(bookingData)
          .eq('id', id)
          .eq('created_by_uid', currentUserId!)
          .select()
          .single();

      logger.i("Updated booking $id");
      return Booking.fromJson(response);
    } catch (e) {
      logger.e("Error updating booking $id", error: e);
      rethrow;
    }
  }

  // --- STAFF LOGIC ---

  // Fetch staff created by THIS user, sorted by name
  Future<List<Staff>> getStaffs() async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('staffs')
          .select()
          .eq('created_by_uid', currentUserId!) // Security filter
          .order('name');

      logger.i("Fetched ${response.length} staffs for user $currentUserId");
      return (response as List).map((json) => Staff.fromJson(json)).toList();
    } catch (e) {
      logger.e("Error fetching staffs", error: e);
      return [];
    }
  }

  // Fetch a staff by phone number (returns null if not found)
  Future<Staff?> getStaffByPhone(String phoneNo) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final response = await _db
          .from('staffs')
          .select()
          .eq('created_by_uid', currentUserId!)
          .eq('phone_no', phoneNo)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return Staff.fromJson(response);
    } catch (e) {
      logger.e("Error fetching staff by phone", error: e);
      return null;
    }
  }

  // Create a new staff
  Future<Staff> createStaff({
    required String name,
    required String phoneNo,
    String? email,
  }) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final staffData = {
        'name': name,
        'phone_no': phoneNo,
        'email': email,
        'created_by_uid': currentUserId,
      };

      // Prevent duplicate-key insertion by checking if a staff with the
      // same phone number already exists for this user. If found, return
      // the existing record instead of attempting to insert.
      final existing = await getStaffByPhone(phoneNo);
      if (existing != null) {
        logger.w(
          "Staff with phone $phoneNo already exists; returning existing staff.",
        );
        return existing;
      }

      final response = await _db
          .from('staffs')
          .insert(staffData)
          .select()
          .single();

      logger.i("Created staff: $name");
      return Staff.fromJson(response);
    } catch (e) {
      logger.e("Error creating staff", error: e);
      rethrow;
    }
  }

  // Update an existing staff record
  Future<Staff> updateStaff({
    required String id,
    required String name,
    required String phoneNo,
    String? email,
  }) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      final staffData = {'name': name, 'phone_no': phoneNo, 'email': email};

      final response = await _db
          .from('staffs')
          .update(staffData)
          .eq('id', id)
          .eq('created_by_uid', currentUserId!)
          .select()
          .single();

      logger.i("Updated staff $id");
      return Staff.fromJson(response);
    } catch (e) {
      logger.e("Error updating staff $id", error: e);
      rethrow;
    }
  }

  // Delete a staff record
  Future<void> deleteStaff(String id) async {
    try {
      if (currentUserId == null) throw Exception("User not authenticated");

      await _db
          .from('staffs')
          .delete()
          .eq('id', id)
          .eq('created_by_uid', currentUserId!);

      logger.i("Deleted staff $id");
    } catch (e) {
      logger.e("Error deleting staff $id", error: e);
      rethrow;
    }
  }
}
