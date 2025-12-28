import 'package:flutter/material.dart';
import '../models/booking_item_model.dart';
import '../models/menu_item_model.dart';
import '../services/database_service.dart';

class BookingItemsSelector extends StatefulWidget {
  final List<BookingItem> selectedItems;
  final Function(List<BookingItem>) onItemsChanged;

  const BookingItemsSelector({
    super.key,
    required this.selectedItems,
    required this.onItemsChanged,
  });

  @override
  State<BookingItemsSelector> createState() => _BookingItemsSelectorState();
}

class _BookingItemsSelectorState extends State<BookingItemsSelector> {
  final DatabaseService _db = DatabaseService();
  final List<String> _categories = ['Food', 'Beverages'];

  Map<String, List<MenuItem>> _itemsByCategory = {};
  bool _isLoadingMenus = false;

  @override
  void initState() {
    super.initState();
    _loadMenuItemsByCategory();
  }

  Future<void> _loadMenuItemsByCategory() async {
    setState(() => _isLoadingMenus = true);
    try {
      Map<String, List<MenuItem>> categoryItems = {};

      for (String category in _categories) {
        final items = await _db.getMenuItemsByCategory(category);
        print('DEBUG: Loaded $category - ${items.length} items');
        categoryItems[category] = items;
      }

      if (mounted) {
        setState(() {
          _itemsByCategory = categoryItems;
          _isLoadingMenus = false;
        });
        print('DEBUG: Menu items loaded successfully');
      }
    } catch (e) {
      print('DEBUG: Error loading menu items: $e');
      if (mounted) {
        setState(() => _isLoadingMenus = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading menu items: $e')));
      }
    }
  }

  void _showCategoryMenuDialog() {
    if (_isLoadingMenus) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Loading menu items...')));
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Menu Items'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Food Category
                _buildCategorySection('Food', _itemsByCategory['Food'] ?? []),
                const SizedBox(height: 20),

                // Beverages Category
                _buildCategorySection(
                  'Beverages',
                  _itemsByCategory['Beverages'] ?? [],
                ),

                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _showCreateNewMenuItemDialog();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create New Menu Item'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(String category, List<MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          category,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'No items in $category',
              style: TextStyle(
                color: Colors.grey[400],
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[700] ?? Colors.grey),
              borderRadius: BorderRadius.circular(6),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Colors.grey[700]),
              itemBuilder: (context, idx) {
                final item = items[idx];
                final price = item.sellingPrice ?? item.costPrice;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    item.description ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    '${price.toStringAsFixed(2)} AED',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    _showQuantityDialog(item);
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  void _showQuantityDialog(MenuItem menuItem) {
    int quantity = 1;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Add ${menuItem.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Quantity:', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () =>
                        setState(() => quantity = (quantity - 1).clamp(1, 999)),
                  ),
                  SizedBox(
                    width: 60,
                    child: TextField(
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      controller: TextEditingController(
                        text: quantity.toString(),
                      ),
                      onChanged: (val) {
                        final parsed = int.tryParse(val);
                        if (parsed != null && parsed > 0) {
                          setState(() => quantity = parsed);
                        }
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => setState(() => quantity++),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newItem = BookingItem(
                  menuItemsId: menuItem.id,
                  quantity: quantity,
                  customItemName: menuItem.name,
                );
                final updatedItems = [...widget.selectedItems, newItem];
                widget.onItemsChanged(updatedItems);
                Navigator.of(ctx).pop();
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateNewMenuItemDialog() {
    final nameCtrl = TextEditingController();
    final costPriceCtrl = TextEditingController();
    final sellingPriceCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    String? selectedCategory;
    int quantity = 1;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Create New Menu Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Item Name *',
                    hintText: 'e.g., Biryani',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: costPriceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Cost Price (AED) *',
                    hintText: '0.00',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sellingPriceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Selling Price (AED)',
                    hintText: '0.00 (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Item details (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: const [
                    DropdownMenuItem(value: 'Food', child: Text('Food')),
                    DropdownMenuItem(
                      value: 'Beverages',
                      child: Text('Beverages'),
                    ),
                  ],
                  onChanged: (val) => setState(() => selectedCategory = val),
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Quantity to add:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => setState(
                        () => quantity = (quantity - 1).clamp(1, 999),
                      ),
                    ),
                    SizedBox(
                      width: 60,
                      child: TextField(
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        controller: TextEditingController(
                          text: quantity.toString(),
                        ),
                        onChanged: (val) {
                          final parsed = int.tryParse(val);
                          if (parsed != null && parsed > 0) {
                            setState(() => quantity = parsed);
                          }
                        },
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => setState(() => quantity++),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final costPriceStr = costPriceCtrl.text.trim();

                if (name.isEmpty || costPriceStr.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please fill in required fields (Name, Cost Price, Category)',
                      ),
                    ),
                  );
                  return;
                }

                if (selectedCategory == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a category')),
                  );
                  return;
                }

                final costPrice = double.tryParse(costPriceStr);
                if (costPrice == null || costPrice < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid cost price')),
                  );
                  return;
                }

                final sellingPrice = double.tryParse(
                  sellingPriceCtrl.text.trim(),
                );

                try {
                  // Create the menu item in the database
                  final newMenuItem = await _db.createMenuItem(
                    name: name,
                    costPrice: costPrice,
                    sellingPrice: sellingPrice,
                    description: descriptionCtrl.text.trim().isEmpty
                        ? null
                        : descriptionCtrl.text.trim(),
                    category: selectedCategory,
                    isAvailable: true,
                  );

                  // Add it to the selected items with the specified quantity
                  final bookingItem = BookingItem(
                    menuItemsId: newMenuItem.id,
                    quantity: quantity,
                    customItemName: name,
                  );
                  final updatedItems = [...widget.selectedItems, bookingItem];
                  widget.onItemsChanged(updatedItems);

                  // Refresh menu list
                  await _loadMenuItemsByCategory();

                  if (mounted) {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Menu item "$name" created and added'),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error creating item: $e')),
                    );
                  }
                }
              },
              child: const Text('Create & Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 1: Add Menu Items to Your Booking',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.amber,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Selected Items: ${widget.selectedItems.length}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showCategoryMenuDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
              ),
            ],
          ),
        ),
        if (widget.selectedItems.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[600] ?? Colors.grey),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[900],
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[400], size: 32),
                  const SizedBox(height: 8),
                  Text(
                    'No items added yet. Tap "Add Item" to select from Food and Beverages categories.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[700] ?? Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.selectedItems.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Colors.grey[700]),
              itemBuilder: (context, idx) {
                final item = widget.selectedItems[idx];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  title: Text(
                    item.customItemName ?? 'Menu Item ${idx + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Quantity: ${item.quantity}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {
                      final updated = [...widget.selectedItems..removeAt(idx)];
                      widget.onItemsChanged(updated);
                    },
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
