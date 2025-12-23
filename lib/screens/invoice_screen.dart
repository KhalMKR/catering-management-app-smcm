import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../models/booking_model.dart';
import '../models/client_model.dart';

// We reuse the DocumentItem model for UI display
class DocumentItem {
  final String id;
  final String entityName;
  final double amount;
  final String date;
  final String status;
  final bool isReceipt; // To categorize

  DocumentItem({
    required this.id,
    required this.entityName,
    required this.amount,
    required this.date,
    required this.status,
    required this.isReceipt,
  });
}

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  // 0 = Invoices, 1 = Receipts
  int _selectedTab = 0; 
  bool _isLoading = true;
  List<DocumentItem> _allDocuments = [];
  final DatabaseService _databaseService = DatabaseService();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      // 1. Fetch Clients and Bookings in parallel
      final futures = await Future.wait([
        _databaseService.getClients(),
        _databaseService.getBookings(),
      ]);

      final clients = futures[0] as List<Client>;
      final bookings = futures[1] as List<Booking>;

      // 2. Create a map for quick Client Name lookup (ID -> Name)
      final Map<String, String> clientNames = {
        for (var c in clients) c.id: c.name
      };

      // 3. Convert Bookings to DocumentItems
      final List<DocumentItem> mappedDocs = bookings.map((booking) {
        // Look up client name, fallback to "Unknown" if deleted/missing
        final clientName = clientNames[booking.clientId] ?? "Unknown Client";
        
        // Determine if this qualifies as a Receipt (Paid/Completed)
        // Adjust logic based on your preferred Status strings
        final isPaid = booking.status.toLowerCase() == 'completed' || 
                       booking.status.toLowerCase() == 'paid';

        return DocumentItem(
          id: booking.id?.substring(0, 8).toUpperCase() ?? "Unknown", // Short ID
          entityName: clientName,
          amount: booking.totalPrice,
          date: booking.eventDate,
          status: booking.status,
          isReceipt: isPaid, 
        );
      }).toList();

      if (mounted) {
        setState(() {
          _allDocuments = mappedDocs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading data: $e"), backgroundColor: Colors.red),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _showPdfExportDialog(BuildContext context, DocumentItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardGrey,
        title: const Text("Export PDF", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.picture_as_pdf, size: 50, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              "Generate ${_selectedTab == 0 ? 'Invoice' : 'Receipt'}?",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Ref: ${item.id}\nClient: ${item.entityName}",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("PDF exported successfully! (Simulated)"),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text("Export"),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'paid' || s == 'completed') return Colors.green.withValues(alpha: 0.2);
    if (s == 'pending') return Colors.orange.withValues(alpha: 0.2);
    if (s == 'cancelled') return Colors.red.withValues(alpha: 0.2);
    return Colors.grey.withValues(alpha: 0.2);
  }

  Color _getStatusTextColor(String status) {
    final s = status.toLowerCase();
    if (s == 'paid' || s == 'completed') return Colors.green;
    if (s == 'pending') return Colors.orange;
    if (s == 'cancelled') return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    // FILTER LOGIC:
    // Tab 0 (Invoices) = Show ALL bookings (Every booking needs an invoice)
    // Tab 1 (Receipts) = Show ONLY Paid/Completed bookings
    final List<DocumentItem> currentList = _selectedTab == 0 
        ? _allDocuments 
        : _allDocuments.where((doc) => doc.isReceipt).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Documents"),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchData, // Allow manual refresh
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
        : Column(
        children: [
          // 1. Tab Selection Row
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            color: Colors.black,
            child: Row(
              children: [
                _buildTabButton("Invoices", 0),
                const SizedBox(width: 12),
                _buildTabButton("Receipts", 1),
              ],
            ),
          ),

          // 2. Count Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${currentList.length} ${_selectedTab == 0 ? 'invoices' : 'receipts'}",
                  style: const TextStyle(color: Colors.white54),
                ),
                const Row(
                  children: [
                    Icon(Icons.sort, color: AppTheme.primaryGold, size: 16),
                    SizedBox(width: 4),
                    Text("Sort", style: TextStyle(color: AppTheme.primaryGold)),
                  ],
                )
              ],
            ),
          ),

          // 3. Document List
          Expanded(
            child: currentList.isEmpty 
            ? _buildEmptyState()
            : ListView.builder(
              itemCount: currentList.length,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                final item = currentList[index];
                return GestureDetector(
                  onTap: () => _showPdfExportDialog(context, item),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardGrey,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Display shortened Booking ID as Invoice/Receipt ID
                            Text(
                              "${_selectedTab == 0 ? 'INV' : 'REC'}-${item.id}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(item.status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.status,
                                style: TextStyle(
                                  color: _getStatusTextColor(item.status),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.entityName,
                          style: const TextStyle(color: Colors.white54, fontSize: 14),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(color: Colors.white10, height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "RM ${item.amount.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              item.date,
                              style: const TextStyle(color: Colors.white38, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_off, size: 50, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            _selectedTab == 0 ? "No invoices found" : "No receipts found",
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final bool isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : AppTheme.cardGrey,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}