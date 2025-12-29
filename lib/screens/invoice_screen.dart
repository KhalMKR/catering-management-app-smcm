import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../services/supabase_service.dart';
import '../services/pdf_generator.dart'; 
import '../models/booking_model.dart';
import '../models/booking_item_model.dart';
import '../models/client_model.dart';
import '../models/menu_item_model.dart';

class DocumentItem {
  final String fullId;
  final String displayId;
  final String entityName;
  final double amount;
  final String date;
  final String status;
  final bool isReceipt;

  DocumentItem({
    required this.fullId,
    required this.displayId,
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
      final futures = await Future.wait([
        _databaseService.getClients(),
        _databaseService.getBookings(),
        _databaseService.getMenuItems(),
        SupabaseService.client.from('booking_items').select(),
      ]);

      final clients = futures[0] as List<Client>;
      final bookings = futures[1] as List<Booking>;
      final menuItems = futures[2] as List<MenuItem>;
      final rawBookingItems = futures[3] as List<dynamic>;

      final List<BookingItem> allBookingItems = rawBookingItems
          .map((json) => BookingItem.fromJson(json))
          .toList();

      final Map<String, String> clientNames = {
        for (var c in clients) c.id: c.name
      };
      
      final Map<String, double> priceById = {
        for (var m in menuItems) m.id: (m.sellingPrice ?? m.costPrice)
      };

      final Map<String, double> priceByName = {
        for (var m in menuItems) m.name.trim().toLowerCase(): (m.sellingPrice ?? m.costPrice)
      };

      final List<DocumentItem> mappedDocs = bookings.map((booking) {
        final clientName = clientNames[booking.clientId] ?? "Unknown Client";
        final isPaid = booking.status.toLowerCase() == 'completed' || 
                       booking.status.toLowerCase() == 'paid';

        double calculatedTotal = 0.0;
        final itemsForThisBooking = allBookingItems
            .where((item) => item.bookingId == booking.id)
            .toList();
        
        for (var item in itemsForThisBooking) {
          double price = 0.0;
          if (item.menuItemsId != null && priceById.containsKey(item.menuItemsId)) {
            price = priceById[item.menuItemsId]!;
          } else if (item.customItemName != null) {
            final cleanName = item.customItemName!.trim().toLowerCase();
            if (priceByName.containsKey(cleanName)) {
              price = priceByName[cleanName]!;
            }
          }
          calculatedTotal += (price * item.quantity);
        }

        final finalAmount = calculatedTotal > 0 ? calculatedTotal : booking.totalPrice;

        return DocumentItem(
          fullId: booking.id ?? '',
          displayId: booking.id?.substring(0, 8).toUpperCase() ?? "Unknown",
          entityName: clientName,
          amount: finalAmount, 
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openInvoiceDetails(DocumentItem item) async {
    await showDialog(
      context: context,
      builder: (ctx) => InvoiceDetailDialog(
        bookingId: item.fullId,
        displayId: item.displayId,
        clientName: item.entityName,
      ),
    );
    _fetchData(); 
  }

  @override
  Widget build(BuildContext context) {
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
            onPressed: _fetchData,
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
        : Column(
        children: [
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
          Expanded(
            child: currentList.isEmpty 
            ? _buildEmptyState()
            : ListView.builder(
              itemCount: currentList.length,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                final item = currentList[index];
                return GestureDetector(
                  onTap: () => _openInvoiceDetails(item),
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
                            Text(
                              "${_selectedTab == 0 ? 'INV' : 'REC'}-${item.displayId}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            _buildStatusBadge(item.status),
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

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    final s = status.toLowerCase();
    
    if (s == 'paid' || s == 'completed') {
      bg = Colors.green.withValues(alpha: 0.2);
      text = Colors.green;
    } else if (s == 'pending') {
      bg = Colors.orange.withValues(alpha: 0.2);
      text = Colors.orange;
    } else if (s == 'cancelled') {
      bg = Colors.red.withValues(alpha: 0.2);
      text = Colors.red;
    } else {
      bg = Colors.grey.withValues(alpha: 0.2);
      text = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: text,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_off, size: 50, color: Colors.white24),
          SizedBox(height: 16),
          Text("No documents found", style: TextStyle(color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final bool isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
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

class InvoiceDetailDialog extends StatefulWidget {
  final String bookingId;
  final String displayId;
  final String clientName;

  const InvoiceDetailDialog({
    super.key,
    required this.bookingId,
    required this.displayId,
    required this.clientName,
  });

  @override
  State<InvoiceDetailDialog> createState() => _InvoiceDetailDialogState();
}

class _InvoiceDetailDialogState extends State<InvoiceDetailDialog> {
  final DatabaseService _db = DatabaseService();
  bool _isLoading = true;
  bool _isExporting = false;
  
  Booking? _booking;
  Client? _client; 
  List<BookingItem> _items = [];
  Map<String, double> _itemPrices = {}; 
  Map<String, String> _itemNames = {}; 
  Map<String, double> _priceByName = {};
  
  String _currentStatus = 'pending';

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final results = await Future.wait([
        _db.getBookings(), 
        _db.getBookingDetails(widget.bookingId),
        _db.getMenuItems(),
        _db.getClients(), 
      ]);

      final allBookings = results[0] as List<Booking>;
      final booking = allBookings.firstWhere(
        (b) => b.id == widget.bookingId, 
        orElse: () => Booking(clientId: '', eventDate: '', totalPrice: 0),
      );

      final bookingItems = results[1] as List<BookingItem>;
      final menuItems = results[2] as List<MenuItem>;
      final clients = results[3] as List<Client>;
      
      final client = clients.firstWhere(
        (c) => c.id == booking.clientId,
        orElse: () => Client(id: '', name: widget.clientName, phoneNo: ''),
      );

      final priceMap = { for (var m in menuItems) m.id : (m.sellingPrice ?? m.costPrice) };
      final nameMap = { for (var m in menuItems) m.id : m.name };
      final namePriceMap = { for (var m in menuItems) m.name.trim().toLowerCase() : (m.sellingPrice ?? m.costPrice) };

      if (mounted) {
        setState(() {
          _booking = booking;
          _client = client;
          _items = bookingItems;
          _itemPrices = priceMap;
          _itemNames = nameMap;
          _priceByName = namePriceMap;
          _currentStatus = booking.status.toLowerCase();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double _calculateTotal() {
    double total = 0;
    for (var item in _items) {
      double price = 0.0;
      if (item.menuItemsId != null && _itemPrices.containsKey(item.menuItemsId)) {
        price = _itemPrices[item.menuItemsId]!;
      } else if (item.customItemName != null) {
        final cleanName = item.customItemName!.trim().toLowerCase();
        if (_priceByName.containsKey(cleanName)) {
          price = _priceByName[cleanName]!;
        }
      }
      total += price * item.quantity;
    }
    return total > 0 ? total : (_booking?.totalPrice ?? 0.0);
  }

  Future<void> _updateStatus(String newStatus) async {
    if (_booking == null) return;
    try {
      final double total = _calculateTotal();
      final Map<String, dynamic> updateData = {
        'status': newStatus,
        'total_price': total, 
      };

      await _db.updateBooking(id: widget.bookingId, bookingData: updateData);
      
      if (mounted) {
        setState(() {
          _currentStatus = newStatus;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Status updated to $newStatus")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update status")),
      );
    }
  }

  Future<void> _exportPdf() async {
    if (_booking == null || _client == null) return;
    
    setState(() => _isExporting = true);
    
    try {
      final isReceipt = ['paid', 'completed'].contains(_currentStatus.toLowerCase());
      
      await PdfGenerator.generateAndOpen(
        booking: _booking!,
        client: _client!,
        items: _items,
        itemNames: _itemNames,
        itemPrices: _itemPrices,
        isReceipt: isReceipt,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("PDF Generated & Opened!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return AlertDialog(
        backgroundColor: AppTheme.cardGrey,
        content: const SizedBox(
          height: 100, 
          child: Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
        ),
      );
    }

    final double total = _calculateTotal();
    final bool isReceipt = ['paid', 'completed'].contains(_currentStatus.toLowerCase());
    
    return AlertDialog(
      backgroundColor: AppTheme.cardGrey,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isReceipt ? "Receipt Summary" : "Invoice Summary", 
            style: const TextStyle(color: Colors.white)
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white54),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(
                isReceipt ? "Receipt ID" : "Invoice ID", 
                "${isReceipt ? 'REC' : 'INV'}-${widget.displayId}"
              ),
              _buildDetailRow("Client", widget.clientName),
              _buildDetailRow("Date", _booking?.eventDate ?? "N/A"),
              _buildDetailRow("Event", _booking?.eventName ?? "N/A"),
              const SizedBox(height: 16),
              const Divider(color: Colors.white24),
              const SizedBox(height: 8),

              const Row(
                children: [
                  Expanded(flex: 3, child: Text("Item", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                  Expanded(flex: 1, child: Text("Qty", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Price", textAlign: TextAlign.right, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 8),

              if (_items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text("No items recorded", style: TextStyle(color: Colors.white30, fontStyle: FontStyle.italic)),
                )
              else
                ..._items.map((item) {
                  double price = 0.0;
                   if (item.menuItemsId != null && _itemPrices.containsKey(item.menuItemsId)) {
                    price = _itemPrices[item.menuItemsId]!;
                  } else if (item.customItemName != null) {
                    final cleanName = item.customItemName!.trim().toLowerCase();
                    if (_priceByName.containsKey(cleanName)) {
                      price = _priceByName[cleanName]!;
                    }
                  }

                  final rowTotal = price * item.quantity;
                  
                  String displayName = item.customItemName ?? '';
                  if (displayName.isEmpty || displayName == 'Unknown Item') {
                    displayName = _itemNames[item.menuItemsId] ?? "Unknown Item";
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(flex: 3, child: Text(displayName, style: const TextStyle(color: Colors.white))),
                        Expanded(flex: 1, child: Text("${item.quantity}", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70))),
                        Expanded(flex: 2, child: Text(price > 0 ? "RM ${rowTotal.toStringAsFixed(2)}" : "-", textAlign: TextAlign.right, style: const TextStyle(color: Colors.white70))),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 8),
              const Divider(color: Colors.white24),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total Amount", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("RM ${total.toStringAsFixed(2)}", style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 20)),
                ],
              ),
              
              const SizedBox(height: 24),
              
              const Text("Payment Status:", style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: ['pending', 'paid', 'completed', 'cancelled'].contains(_currentStatus) ? _currentStatus : 'pending',
                    isExpanded: true,
                    dropdownColor: AppTheme.cardGrey,
                    style: const TextStyle(color: Colors.white),
                    items: const [
                      DropdownMenuItem(value: 'pending', child: Text("⏳ Pending")),
                      DropdownMenuItem(value: 'paid', child: Text("✅ Paid")),
                      DropdownMenuItem(value: 'completed', child: Text("🏁 Completed")),
                      DropdownMenuItem(value: 'cancelled', child: Text("❌ Cancelled")),
                    ],
                    onChanged: (val) {
                      if (val != null) _updateStatus(val);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isExporting ? null : _exportPdf,
            icon: _isExporting 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.picture_as_pdf),
            label: Text(_isExporting ? "Generating..." : "Export to PDF"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12))),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}