import 'package:flutter/material.dart';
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
    
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final appBarBg = Theme.of(context).appBarTheme.backgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text("Documents"),
        centerTitle: false,
        backgroundColor: appBarBg,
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
            color: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.grey[200],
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
                  style: TextStyle(color: subTextColor),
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
                      color: cardColor, 
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withOpacity(0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${_selectedTab == 0 ? 'INV' : 'REC'}-${item.displayId}",
                              style: TextStyle(
                                color: textColor,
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
                          style: TextStyle(color: subTextColor, fontSize: 14),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(color: Colors.grey.withOpacity(0.2), height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "RM ${item.amount.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              item.date,
                              style: TextStyle(color: subTextColor, fontSize: 12),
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
      bg = Colors.green.withOpacity(0.2);
      text = Colors.green;
    } else if (s == 'pending') {
      bg = Colors.orange.withOpacity(0.2);
      text = Colors.orange;
    } else if (s == 'cancelled') {
      bg = Colors.red.withOpacity(0.2);
      text = Colors.red;
    } else {
      bg = Colors.grey.withOpacity(0.2);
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_off, size: 50, color: Theme.of(context).disabledColor),
          const SizedBox(height: 16),
          Text("No documents found", style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final bool isSelected = _selectedTab == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final selectedBg = isDark ? Colors.white : Colors.black;
    final selectedText = isDark ? Colors.black : Colors.white;
    final unselectedBg = Theme.of(context).cardColor;
    final unselectedText = Theme.of(context).textTheme.bodyMedium?.color;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : unselectedBg,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? selectedText : unselectedText,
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

  Future<void> _showPaymentConfirmation() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).textTheme.bodyLarge?.color;
        
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text("Confirm Payment", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          content: Text(
            "Are you sure you want to mark this invoice as PAID?\n\nThis will update the revenue dashboard and enable receipt generation.",
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Confirm Paid", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );

    if (confirmed == true) {
      _updateStatus('paid');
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
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;
    final canvasColor = Theme.of(context).canvasColor;

    if (_isLoading) {
      return AlertDialog(
        backgroundColor: cardColor,
        content: const SizedBox(
          height: 100, 
          child: Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
        ),
      );
    }

    final double total = _calculateTotal();
    final bool isReceipt = ['paid', 'completed'].contains(_currentStatus.toLowerCase());
    
    return AlertDialog(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isReceipt ? "Receipt Summary" : "Invoice Summary", 
            style: TextStyle(color: textColor)
          ),
          IconButton(
            icon: Icon(Icons.close, color: subTextColor),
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
              _buildDetailRow(isReceipt ? "Receipt ID" : "Invoice ID", "${isReceipt ? 'REC' : 'INV'}-${widget.displayId}", textColor),
              _buildDetailRow("Client", widget.clientName, textColor),
              _buildDetailRow("Date", _booking?.eventDate ?? "N/A", textColor),
              _buildDetailRow("Event", _booking?.eventName ?? "N/A", textColor),
              const SizedBox(height: 16),
              Divider(color: Colors.grey.withOpacity(0.2)),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(flex: 3, child: Text("Item", style: TextStyle(color: subTextColor, fontWeight: FontWeight.bold))),
                  Expanded(flex: 1, child: Text("Qty", textAlign: TextAlign.center, style: TextStyle(color: subTextColor, fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Price", textAlign: TextAlign.right, style: TextStyle(color: subTextColor, fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 8),

              if (_items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text("No items recorded", style: TextStyle(color: subTextColor, fontStyle: FontStyle.italic)),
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
                        Expanded(flex: 3, child: Text(displayName, style: TextStyle(color: textColor))),
                        Expanded(flex: 1, child: Text("${item.quantity}", textAlign: TextAlign.center, style: TextStyle(color: subTextColor))),
                        Expanded(flex: 2, child: Text(price > 0 ? "RM ${rowTotal.toStringAsFixed(2)}" : "-", textAlign: TextAlign.right, style: TextStyle(color: subTextColor))),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 8),
              Divider(color: Colors.grey.withOpacity(0.2)),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Total Amount", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("RM ${total.toStringAsFixed(2)}", style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 20)),
                ],
              ),
              
              const SizedBox(height: 24),
              
              Text("Payment Status:", style: TextStyle(color: subTextColor, fontSize: 12)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: canvasColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: ['pending', 'paid', 'completed', 'cancelled'].contains(_currentStatus) ? _currentStatus : 'pending',
                    isExpanded: true,
                    dropdownColor: cardColor,
                    style: TextStyle(color: textColor),
                    items: const [
                      DropdownMenuItem(value: 'pending', child: Text("⏳ Pending")),
                      DropdownMenuItem(value: 'paid', child: Text("✅ Paid")),
                      DropdownMenuItem(value: 'completed', child: Text("🏁 Completed")),
                      DropdownMenuItem(value: 'cancelled', child: Text("❌ Cancelled")),
                    ],

                    onChanged: (val) {
                      if (val == null) return;
                      if (val == 'paid' && _currentStatus == 'pending') {
                        _showPaymentConfirmation();
                      } else {
                        _updateStatus(val);
                      }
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

  Widget _buildDetailRow(String label, String value, Color? textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12))),
          Expanded(child: Text(value, style: TextStyle(color: textColor, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}