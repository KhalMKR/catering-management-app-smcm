import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/supabase_service.dart';
import '../models/booking_model.dart';
import '../theme/app_theme.dart';
import 'booking_wizard.dart';
import 'edit_booking_page.dart';

class BookingsScreenContent extends StatefulWidget {
  const BookingsScreenContent({super.key});

  @override
  State<BookingsScreenContent> createState() => _BookingsScreenContentState();
}

class _BookingsScreenContentState extends State<BookingsScreenContent> {
  final DatabaseService _db = DatabaseService();
  bool _loading = true;
  List<Booking> _bookings = [];
  Map<String, double> _calculatedPrices = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  double _safeDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    
    try {
      // 1. Fetch Bookings
      final list = await _db.getBookings();

      // 2. Fetch Items for Pricing
      final client = SupabaseService.client;
      final itemsResp = await client.from('booking_items').select();
      final menuResp = await client.from('menu_items').select();

      final allItems = (itemsResp as List).cast<Map<String, dynamic>>();
      final allMenu = (menuResp as List).cast<Map<String, dynamic>>();

      final priceMap = { 
        for (var m in allMenu) 
          m['id'].toString() : _safeDouble(m['selling_price'] ?? m['cost_price']) 
      };
      
      final namePriceMap = { 
        for (var m in allMenu) 
          (m['name'] ?? '').toString().trim().toLowerCase() : _safeDouble(m['selling_price'] ?? m['cost_price']) 
      };

      final Map<String, double> newPrices = {};

      for (var booking in list) {
        final bId = booking.id;
        if (bId == null) continue;

        final items = allItems.where((i) => i['booking_id'].toString() == bId).toList();
        double total = 0.0;
        
        for (var item in items) {
           double price = 0.0;
           final menuId = item['menu_items_id']?.toString();
           final customName = item['custom_item_name']?.toString().trim().toLowerCase();
           final qty = _safeDouble(item['quantity']); // Safely handle quantity too

           if (menuId != null && priceMap.containsKey(menuId)) {
             price = priceMap[menuId]!;
           } else if (customName != null && namePriceMap.containsKey(customName)) {
             price = namePriceMap[customName]!;
           }
           total += (price * qty);
        }
        newPrices[bId] = total > 0 ? total : booking.totalPrice;
      }

      if (mounted) {
        setState(() {
          _bookings = list;
          _calculatedPrices = newPrices;
          _loading = false;
        });
      }
    } catch (e) {
      // Prevent infinite loading state on error
      if (mounted) setState(() => _loading = false);
      print("Error loading bookings: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic Theme Colors
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryGold), 
            onPressed: _load
          ),
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryGold),
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const BookingWizardPage())
            ).then((_) => _load()),
          ),
        ],
      ),
      backgroundColor: scaffoldBg,
      body: _buildBody(cardColor, textColor, subTextColor),
    );
  }

  Widget _buildBody(Color cardColor, Color? textColor, Color? subTextColor) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold));
    }

    if (_bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No bookings yet', style: TextStyle(color: subTextColor)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const BookingWizardPage())
              ).then((_) => _load()),
              child: const Text('Create first booking'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppTheme.primaryGold,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _bookings.length,
        itemBuilder: (context, i) {
          final b = _bookings[i];
          final realPrice = _calculatedPrices[b.id] ?? b.totalPrice;

          return Card(
            color: cardColor,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(
                b.eventName, 
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold)
              ),
              subtitle: Text(
                '${b.eventDate} • ${b.eventType}', 
                style: TextStyle(color: subTextColor)
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'RM ${realPrice.toStringAsFixed(2)}', 
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.edit, color: subTextColor),
                    onPressed: () async {
                      final updated = await Navigator.of(context).push<Booking>(
                        MaterialPageRoute(builder: (ctx) => EditBookingPage(booking: b))
                      );
                      if (updated != null) _load();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}