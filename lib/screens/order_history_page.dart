import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/client_model.dart';
import '../models/booking_model.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';

class OrderHistoryPage extends StatefulWidget {
  final Client client;

  const OrderHistoryPage({super.key, required this.client});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  final _databaseService = DatabaseService();
  List<Booking> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClientBookings();
  }

  Future<void> _loadClientBookings() async {
    try {
      final bookings = await _databaseService.getBookingsByClient(
        widget.client.id,
      );
      if (mounted) {
        setState(() {
          _bookings = bookings;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading bookings: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _launchWhatsApp(String phone) async {
    final String url =
        "https://wa.me/$phone?text=Hello from Chung.Co Catering!";
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp. Is it installed?'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.client.name}\'s Bookings'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.message, color: AppTheme.primaryGold),
            onPressed: () => _launchWhatsApp(widget.client.phoneNo),
            tooltip: 'Contact via WhatsApp',
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            )
          : _bookings.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              itemCount: _bookings.length,
              itemBuilder: (context, index) {
                final booking = _bookings[index];
                return _buildBookingCard(booking);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, color: Colors.white54, size: 64),
          SizedBox(height: 16),
          Text(
            'No bookings found',
            style: TextStyle(color: Colors.white54, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      color: AppTheme.cardGrey,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          booking.eventName.isNotEmpty
              ? booking.eventName
              : 'Booking #${booking.id?.substring(0, 8)}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Date: ${booking.eventDate}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              'Type: ${booking.eventType.isNotEmpty ? booking.eventType : 'N/A'}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              'Amount: RM${booking.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(booking.status),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            booking.status.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green.withOpacity(0.7);
      case 'pending':
        return Colors.orange.withOpacity(0.7);
      case 'paid':
        return Colors.blue.withOpacity(0.7);
      case 'cancelled':
        return Colors.red.withOpacity(0.7);
      default:
        return Colors.grey.withOpacity(0.7);
    }
  }
}
