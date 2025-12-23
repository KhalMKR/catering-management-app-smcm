import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/client_model.dart';
import '../theme/app_theme.dart';

// Dummy Order class for demonstration
class Order {
  final String id;
  final DateTime date;
  final double total;
  final String status;

  Order({required this.id, required this.date, required this.total, required this.status});
}

class OrderHistoryPage extends StatelessWidget {
  final Client client;

  const OrderHistoryPage({super.key, required this.client});

  // Dummy data for this client's orders
  List<Order> get _dummyOrders => [
        Order(id: '101', date: DateTime(2024, 5, 20), total: 1250.00, status: 'Completed'),
        Order(id: '102', date: DateTime(2024, 3, 15), total: 850.50, status: 'Completed'),
        Order(id: '103', date: DateTime(2023, 12, 1), total: 2500.00, status: 'Cancelled'),
      ];

  Future<void> _launchWhatsApp(BuildContext context, String phone) async {
    final String url = "https://wa.me/$phone?text=Hello from Aleendz Catering!";
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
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
        title: Text('${client.name}\'s Orders'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.message, color: AppTheme.primaryGold),
            onPressed: () => _launchWhatsApp(context, client.phoneNo),
            tooltip: 'Contact via WhatsApp',
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: ListView.builder(
        itemCount: _dummyOrders.length,
        itemBuilder: (context, index) {
          final order = _dummyOrders[index];
          return Card(
            color: AppTheme.cardGrey,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text('Order #${order.id}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${order.date.day}/${order.date.month}/${order.date.year} - RM${order.total.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white70),
              ),
              trailing: Text(
                order.status,
                style: TextStyle(
                  color: order.status == 'Completed' ? Colors.green : Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}