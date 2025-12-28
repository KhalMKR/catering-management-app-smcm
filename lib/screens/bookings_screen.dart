import 'package:flutter/material.dart';
import '../services/database_service.dart';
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _db.getBookings();
    if (mounted)
      setState(() {
        _bookings = list;
        _loading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryGold),
            onPressed: _load,
          ),
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryGold),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BookingWizardPage(),
              ),
            ).then((_) => _load()),
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'No bookings yet',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BookingWizardPage(),
                ),
              ).then((_) => _load()),
              child: const Text('Create first booking'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _bookings.length,
        itemBuilder: (context, i) {
          final b = _bookings[i];
          return Card(
            color: Colors.grey[900],
            child: ListTile(
              title: Text(
                b.eventName,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${b.eventDate} • ${b.eventType}',
                style: const TextStyle(color: Colors.white60),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '\$${b.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.green),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white70),
                    onPressed: () async {
                      final updated = await Navigator.of(context).push<Booking>(
                        MaterialPageRoute(
                          builder: (ctx) => EditBookingPage(booking: b),
                        ),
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
