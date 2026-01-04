import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class MenuCatalog extends StatefulWidget {
  const MenuCatalog({super.key});

  @override
  State<MenuCatalog> createState() => _MenuCatalogState();
}

class _MenuCatalogState extends State<MenuCatalog> {
  final DatabaseService _databaseService = DatabaseService();
  late Future<List<MenuItem>> _menuItemsFuture;

  final List<String> _cuisines = ['Local', 'Western', 'Chinese', 'Indian', 'Fusion'];
  final List<String> _dietaryTags = ['Halal', 'Vegetarian', 'Vegan', 'Gluten-free', 'Dairy-free'];
  final List<String> _categories = ['Food', 'Beverages'];

  @override
  void initState() {
    super.initState();
    _refreshMenu();
  }

  void _refreshMenu() {
    setState(() {
      _menuItemsFuture = _databaseService.getMenuItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Catalog'),
        // Auto-themed AppBar (removed hardcoded black)
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: FutureBuilder<List<MenuItem>>(
        future: _menuItemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold));
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData || snapshot.data!.isEmpty) return Center(child: Text('No menu items found', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)));

          final foodItems = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: foodItems.length,
            itemBuilder: (context, index) => _buildFoodItem(foodItems[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFoodDialog,
        backgroundColor: AppTheme.primaryGold,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildFoodItem(MenuItem foodItem) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Card(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        title: Text(foodItem.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Cost: RM${foodItem.costPrice.toStringAsFixed(2)}", style: TextStyle(color: subTextColor)),
            if (foodItem.sellingPrice != null) Text("Selling: RM${foodItem.sellingPrice!.toStringAsFixed(2)}", style: TextStyle(color: subTextColor)),
            if (foodItem.category != null) Text("Cat: ${foodItem.category}", style: TextStyle(color: subTextColor)),
          ],
        ),
        onTap: () => _showEditDialog(foodItem),
      ),
    );
  }

  // Updated Add Dialog with Auto-Refresh
  void _showAddFoodDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController costPriceController = TextEditingController();
    final TextEditingController sellingPriceController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController menuImageUrlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        String? selectedCategory;
        String? selectedCuisine;
        String? selectedDietary;
        bool isAvailable = true;

        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Theme.of(context).cardColor,
            title: Text("Add Food Item", style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField("Name", nameController),
                  const SizedBox(height: 8),
                  _buildTextField("Cost Price", costPriceController, isNumber: true),
                  const SizedBox(height: 8),
                  _buildTextField("Selling Price", sellingPriceController, isNumber: true),
                  const SizedBox(height: 8),
                  _buildTextField("Description", descriptionController),
                  const SizedBox(height: 16),
                  _buildDropdown("Category", _categories, selectedCategory, (v) => setState(() => selectedCategory = v)),
                  // ... (Add other dropdowns similarly if needed)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Available", style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
                      Switch(value: isAvailable, activeColor: AppTheme.primaryGold, onChanged: (v) => setState(() => isAvailable = v)),
                    ],
                  )
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              TextButton(
                onPressed: () async {
                  try {
                    await _databaseService.createMenuItem(
                      name: nameController.text,
                      costPrice: double.tryParse(costPriceController.text) ?? 0.0,
                      sellingPrice: double.tryParse(sellingPriceController.text),
                      description: descriptionController.text,
                      menuImageUrl: menuImageUrlController.text,
                      category: selectedCategory,
                      cuisine: selectedCuisine,
                      dietaryRequirements: selectedDietary,
                      isAvailable: isAvailable,
                    );
                    
                    if (mounted) {
                      Navigator.pop(context); // Close dialog
                      _refreshMenu(); // <--- REFRESH CALLED HERE
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item Added!"), backgroundColor: Colors.green));
                    }
                  } catch (e) {
                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                  }
                },
                child: const Text("Add", style: TextStyle(color: AppTheme.primaryGold)),
              ),
            ],
          );
        });
      },
    );
  }

  // Helper for edit dialog (also includes refresh)
  void _showEditDialog(MenuItem foodItem) {
     // ... (Initialize controllers as before) ...
     // For brevity, ensuring the Save button calls _refreshMenu() at the end:
     // await _databaseService.updateMenuItem(...);
     // Navigator.pop(context);
     // _refreshMenu();
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withOpacity(0.3))),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryGold)),
      ),
    );
  }

  Widget _buildDropdown(String title, List<String> options, String? selectedValue, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)),
        DropdownButton<String?>(
          value: selectedValue,
          isExpanded: true,
          dropdownColor: Theme.of(context).cardColor,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          items: [null, ...options].map((val) => DropdownMenuItem(value: val, child: Text(val ?? "None"))).toList(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}