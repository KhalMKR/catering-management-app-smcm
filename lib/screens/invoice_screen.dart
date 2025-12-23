import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Dummy model for the documents
class DocumentItem {
  final String id;
  final String entityName;
  final double amount;
  final String date;
  final String status;

  DocumentItem({
    required this.id,
    required this.entityName,
    required this.amount,
    required this.date,
    required this.status,
  });
}

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  int _selectedTab = 0; // 0 = Invoices, 1 = Receipts
  
  // Dummy Data for Invoices
  final List<DocumentItem> _invoices = [
    DocumentItem(id: "INV-2024-001", entityName: "Acme Corporation", amount: 12450.00, date: "Dec 15, 2024", status: "Unpaid"),
    DocumentItem(id: "INV-2024-002", entityName: "TechStart Inc.", amount: 8920.00, date: "Dec 14, 2024", status: "Paid"),
    DocumentItem(id: "INV-2024-003", entityName: "Global Ventures", amount: 24780.00, date: "Dec 12, 2024", status: "Overdue"),
  ];

  // Dummy Data for Receipts
  final List<DocumentItem> _receipts = [
    DocumentItem(id: "REC-2024-88A", entityName: "Walk-in Client", amount: 150.00, date: "Dec 20, 2024", status: "Issued"),
    DocumentItem(id: "REC-2024-89B", entityName: "Event Deposit", amount: 500.00, date: "Dec 18, 2024", status: "Issued"),
  ];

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
              "Generate PDF for ${item.id}?",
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
                  content: Text("PDF exported successfully!"),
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
    switch (status) {
      case 'Paid':
      case 'Issued':
        return Colors.green.withOpacity(0.2);
      case 'Unpaid':
        return Colors.orange.withOpacity(0.2);
      case 'Overdue':
        return Colors.red.withOpacity(0.2);
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Paid':
      case 'Issued':
        return Colors.green;
      case 'Unpaid':
        return Colors.orange;
      case 'Overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<DocumentItem> currentList = _selectedTab == 0 ? _invoices : _receipts;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Documents"),
        centerTitle: false,
      ),
      body: Column(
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
            child: ListView.builder(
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
                            Text(
                              item.id,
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