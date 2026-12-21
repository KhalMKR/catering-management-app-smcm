import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';
import 'database_service.dart';

class GeminiService {
  final String apiKey =
      'AIzaSyBvcncLDmK4bVCEA0O5wb5TU8f1LGmGgkI'; // Replace with your key
  late final GenerativeModel model;
  final logger = Logger(
    printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
  );
  final DatabaseService _db = DatabaseService();

  GeminiService() {
        // SIMULATED CR-02 - replace retired gemini-2.5-flash model id
    model = GenerativeModel(model: 'models/gemini-3.5-flash-lite', apiKey: apiKey);
  }

  /// Get context about bookings and menu for the AI
  Future<String> _getContextData() async {
    try {
      final bookings = await _db.getBookings();
      final menuItems = await _db.getMenuItems();
      final clients = await _db.getClients();

      // Count today's bookings
      final today = DateTime.now();
      final todayStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final todayBookings = bookings
          .where((b) => b.eventDate.startsWith(todayStr))
          .length;

      // Calculate pax for today
      int todayPax = 0;
      for (var booking in bookings) {
        if (booking.eventDate.startsWith(todayStr)) {
          todayPax += booking.paxCount ?? 0;
        }
      }

      // Get upcoming bookings (next 30 days)
      final upcoming = bookings.where((b) {
        try {
          final eventDate = DateTime.parse(b.eventDate);
          final thirtyDaysLater = today.add(const Duration(days: 30));
          return eventDate.isAfter(today) &&
              eventDate.isBefore(thirtyDaysLater);
        } catch (e) {
          return false;
        }
      }).toList();

      // Build booking calendar summary
      final bookingCalendar = StringBuffer();
      if (upcoming.isNotEmpty) {
        bookingCalendar.writeln('Upcoming Bookings (Next 30 Days):');
        for (var booking in upcoming.take(10)) {
          bookingCalendar.writeln(
            '  - ${booking.eventDate}: ${booking.clientId ?? "Unknown Client"} (${booking.paxCount ?? 0} pax)',
          );
        }
      } else {
        bookingCalendar.writeln('No upcoming bookings in the next 30 days.');
      }

      // Get full menu details by category
      final menuByCategory = <String, List<String>>{};
      for (var item in menuItems) {
        final category = item.category ?? 'Other';
        if (!menuByCategory.containsKey(category)) {
          menuByCategory[category] = [];
        }
        menuByCategory[category]!.add(
          '${item.name} - RM${item.sellingPrice ?? item.costPrice}',
        );
      }

      final menuSummary = StringBuffer();
      menuSummary.writeln('Menu Items by Category:');
      menuByCategory.forEach((category, items) {
        menuSummary.writeln('  $category:');
        for (var item in items.take(5)) {
          menuSummary.writeln('    - $item');
        }
      });

      // Client summary
      final clientSummary = StringBuffer();
      clientSummary.writeln('Clients (Total: ${clients.length}):');
      final vipClients = clients.where((c) => c.isVip).length;
      clientSummary.writeln('  - VIP Clients: $vipClients');
      if (clients.isNotEmpty) {
        clientSummary.writeln('  Recent Clients:');
        for (var client in clients.take(5)) {
          clientSummary.writeln('    - ${client.name} (${client.phoneNo})');
        }
      }

      return '''
CATERING BUSINESS CONTEXT FOR USER'S ACCOUNT:

TODAY'S STATUS:
- Today's Date: $todayStr
- Today's Bookings: $todayBookings/2 (Max 2 per day)
- Today's Pax: $todayPax/100 (Max 100 per day)

${bookingCalendar.toString()}

${menuSummary.toString()}

${clientSummary.toString()}

IMPORTANT BUSINESS RULES:
1. Maximum 2 bookings per day
2. Maximum 100 pax per day
3. Alert if any limits are reached
4. Help with menu recommendations, booking inquiries, and client management
5. All data shown is specific to this user's account only

When asked about availability, bookings, menu, or clients, reference the above data.
''';
    } catch (e) {
      logger.e('Error getting context data', error: e);
      return 'Unable to fetch context. Please try again.';
    }
  }

  /// Send a message to Gemini with catering context
  Future<String> chat(String userMessage) async {
    try {
      if (apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
        return 'API key not configured. Please add your Gemini API key to gemini_service.dart';
      }

      final context = await _getContextData();

      final systemPrompt =
          '''You are a helpful AI assistant for a small catering business. 
Your role is to help the caterer manage bookings, answer customer inquiries, and provide business insights.

$context

Be concise, professional, and helpful. When asked about bookings, reference the current data.
Always alert the caterer if booking or pax limits are approaching or exceeded.''';

      final content = [Content.text('$systemPrompt\n\nUser: $userMessage')];

      final response = await model.generateContent(content);

      logger.i('Gemini response received');
      return response.text ?? 'No response generated';
    } catch (e) {
      logger.e('Error calling Gemini API', error: e);
      return 'Error: Unable to get response. Please check your API key and try again.';
    }
  }

  /// Check if booking limits are exceeded
  Future<Map<String, dynamic>> checkLimits() async {
    try {
      final bookings = await _db.getBookings();
      final today = DateTime.now();
      final todayStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final todayBookings = bookings
          .where((b) => b.eventDate.startsWith(todayStr))
          .length;

      int todayPax = 0;
      for (var booking in bookings) {
        if (booking.eventDate.startsWith(todayStr)) {
          todayPax += booking.paxCount ?? 0;
        }
      }

      return {
        'bookings': todayBookings,
        'bookings_limit': 2,
        'bookings_reached': todayBookings >= 2,
        'pax': todayPax,
        'pax_limit': 100,
        'pax_reached': todayPax >= 100,
      };
    } catch (e) {
      logger.e('Error checking limits', error: e);
      return {};
    }
  }
}
