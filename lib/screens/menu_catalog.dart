import 'package:flutter/material.dart';

class MenuCatalog extends StatefulWidget {
  const MenuCatalog({super.key});

  @override
  State<MenuCatalog> createState() => _MenuCatalogState();
}

class _MenuCatalogState extends State<MenuCatalog> {
  final List<Map<String, dynamic>> _foodItems = [
    {
      "name": "Spaghetti Bolognese",
      "sellingPrice": 12.99,
      "costPrice": 8.50,
      "description": "Classic Italian pasta with rich meat sauce.",
      "isAvailable": true,
    },
    {
      "name": "Caesar Salad",
      "sellingPrice": 9.99,
      "costPrice": 5.00,
      "description": "Crisp romaine lettuce with Caesar dressing.",
      "isAvailable": false,
    },
    // Add more food items as needed
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Catalog'),
        backgroundColor: Colors.black,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _foodItems.length,
        itemBuilder: (context, index) {
          final foodItem = _foodItems[index];
          return _buildFoodItem(
            index: index,
            name: foodItem["name"],
            sellingPrice: foodItem["sellingPrice"],
            costPrice: foodItem["costPrice"],
            description: foodItem["description"],
            isAvailable: foodItem["isAvailable"],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFoodDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFoodItem({
    required int index,
    required String name,
    required double sellingPrice,
    required double costPrice,
    required String description,
    required bool isAvailable,
  }) {
    final foodItem = _foodItems[index];
    final List<String> categories = List<String>.from(foodItem["categories"] ?? []);
    final List<String> cuisines = List<String>.from(foodItem["cuisines"] ?? []);
    final List<String> dietary = List<String>.from(foodItem["dietary"] ?? []);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        title: Text(
          name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Selling Price: RM${sellingPrice.toStringAsFixed(2)}"),
            Text("Cost Price: RM${costPrice.toStringAsFixed(2)}"),
            Text(description),
            const SizedBox(height: 8),
            if (categories.isNotEmpty)
              Text("Categories: ${categories.join(', ')}"),
            if (cuisines.isNotEmpty)
              Text("Cuisine: ${cuisines.join(', ')}"),
            if (dietary.isNotEmpty)
              Text("Dietary: ${dietary.join(', ')}"),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Available:"),
                Switch(
                  value: isAvailable,
                  onChanged: (value) {
                    setState(() {
                      _foodItems[index]["isAvailable"] = value;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
        onTap: () => _showEditDialog(index),
      ),
    );
  }

  void _showEditDialog(int index) {
    final foodItem = _foodItems[index];
    final TextEditingController nameController =
        TextEditingController(text: foodItem["name"]);
    final TextEditingController sellingPriceController =
        TextEditingController(text: foodItem["sellingPrice"].toStringAsFixed(2));
    final TextEditingController costPriceController =
        TextEditingController(text: foodItem["costPrice"].toStringAsFixed(2));
    final TextEditingController descriptionController =
        TextEditingController(text: foodItem["description"]);
    List<String> selectedCategories = List<String>.from(foodItem["categories"] ?? []);
    List<String> selectedCuisines = List<String>.from(foodItem["cuisines"] ?? []);
    List<String> selectedDietary = List<String>.from(foodItem["dietary"] ?? []);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Food Item"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: sellingPriceController,
                  decoration: const InputDecoration(labelText: "Selling Price"),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: costPriceController,
                  decoration: const InputDecoration(labelText: "Cost Price"),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
                const SizedBox(height: 16),
                _buildMultiSelectDropdown(
                  title: "Food Categories",
                  options: ["Appetizers", "Main Courses", "Sides", "Desserts", "Beverages"],
                  selectedValues: selectedCategories,
                  onChanged: (values) {
                    selectedCategories = values;
                  },
                ),
                _buildMultiSelectDropdown(
                  title: "Cuisine",
                  options: ["Local", "Western", "Chinese", "Indian", "Fusion"],
                  selectedValues: selectedCuisines,
                  onChanged: (values) {
                    selectedCuisines = values;
                  },
                ),
                _buildMultiSelectDropdown(
                  title: "Dietary Requirements",
                  options: ["Halal", "Vegetarian", "Vegan", "Gluten-free", "Dairy-free"],
                  selectedValues: selectedDietary,
                  onChanged: (values) {
                    selectedDietary = values;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _foodItems[index] = {
                    "name": nameController.text,
                    "sellingPrice": double.tryParse(sellingPriceController.text) ??
                        foodItem["sellingPrice"],
                    "costPrice": double.tryParse(costPriceController.text) ??
                        foodItem["costPrice"],
                    "description": descriptionController.text,
                    "isAvailable": foodItem["isAvailable"],
                    "categories": selectedCategories,
                    "cuisines": selectedCuisines,
                    "dietary": selectedDietary,
                  };
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Food Successfully Edited")),
                );
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showAddFoodDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController sellingPriceController = TextEditingController();
    final TextEditingController costPriceController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    bool isAvailable = true;
    List<String> selectedCategories = [];
    List<String> selectedCuisines = [];
    List<String> selectedDietary = [];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Food Item"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: sellingPriceController,
                  decoration: const InputDecoration(labelText: "Selling Price"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: costPriceController,
                  decoration: const InputDecoration(labelText: "Cost Price"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
                const SizedBox(height: 8),
                _buildMultiSelectDropdown(
                  title: "Food Categories",
                  options: ["Appetizers", "Main Courses", "Sides", "Desserts", "Beverages"],
                  selectedValues: selectedCategories,
                  onChanged: (values) {
                    selectedCategories = values;
                  },
                ),
                const SizedBox(height: 8),
                _buildMultiSelectDropdown(
                  title: "Cuisine",
                  options: ["Local", "Western", "Chinese", "Indian", "Fusion"],
                  selectedValues: selectedCuisines,
                  onChanged: (values) {
                    selectedCuisines = values;
                  },
                ),
                const SizedBox(height: 8),
                _buildMultiSelectDropdown(
                  title: "Dietary Requirements",
                  options: ["Halal", "Vegetarian", "Vegan", "Gluten-free", "Dairy-free"],
                  selectedValues: selectedDietary,
                  onChanged: (values) {
                    selectedDietary = values;
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Available:"),
                    Switch(
                      value: isAvailable,
                      onChanged: (value) {
                        isAvailable = value;
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _foodItems.add({
                    "name": nameController.text,
                    "sellingPrice": double.tryParse(sellingPriceController.text) ?? 0.0,
                    "costPrice": double.tryParse(costPriceController.text) ?? 0.0,
                    "description": descriptionController.text,
                    "isAvailable": isAvailable,
                    "categories": selectedCategories,
                    "cuisines": selectedCuisines,
                    "dietary": selectedDietary,
                  });
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("New Food Successfully Added")),
                );
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMultiSelectDropdown({
    required String title,
    required List<String> options,
    required List<String> selectedValues,
    required Function(List<String>) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selectedValues.contains(option);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    selectedValues.remove(option);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("$option deselected in $title"),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  } else if (!selectedValues.contains(option)) {
                    selectedValues.add(option);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("$option selected in $title"),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                  onChanged(selectedValues);
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue.shade100 : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.blue : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}