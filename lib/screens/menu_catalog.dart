import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';
import '../services/database_service.dart';

class MenuCatalog extends StatefulWidget {
  const MenuCatalog({super.key});

  @override
  State<MenuCatalog> createState() => _MenuCatalogState();
}

class _MenuCatalogState extends State<MenuCatalog> {
  final DatabaseService _databaseService = DatabaseService();
  late Future<List<MenuItem>> _menuItemsFuture;

  final List<String> _cuisines = [
    'Local',
    'Western',
    'Chinese',
    'Indian',
    'Fusion',
  ];
  final List<String> _dietaryTags = [
    'Halal',
    'Vegetarian',
    'Vegan',
    'Gluten-free',
    'Dairy-free',
  ];
  final List<String> _categories = ['Food', 'Beverages'];

  @override
  void initState() {
    super.initState();
    _menuItemsFuture = _databaseService.getMenuItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Catalog'),
        backgroundColor: Colors.black,
      ),
      body: FutureBuilder<List<MenuItem>>(
        future: _menuItemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No menu items found'));
          }

          final foodItems = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: foodItems.length,
            itemBuilder: (context, index) {
              final foodItem = foodItems[index];
              return _buildFoodItem(foodItem);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFoodDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFoodItem(MenuItem foodItem) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        title: Text(
          foodItem.name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Cost Price: RM${foodItem.costPrice.toStringAsFixed(2)}"),
            if (foodItem.sellingPrice != null)
              Text(
                "Selling Price: RM${foodItem.sellingPrice!.toStringAsFixed(2)}",
              ),
            if (foodItem.description != null &&
                foodItem.description!.isNotEmpty)
              Text(foodItem.description!),
            const SizedBox(height: 8),
            if (foodItem.category != null)
              Text("Category: ${foodItem.category}"),
            if (foodItem.cuisine != null) Text("Cuisine: ${foodItem.cuisine}"),
            if (foodItem.dietaryRequirements != null)
              Text("Dietary: ${foodItem.dietaryRequirements}"),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Available:"),
                Switch(
                  value: foodItem.isAvailable,
                  onChanged: (value) {
                    // TODO: Implement update to database
                  },
                ),
              ],
            ),
          ],
        ),
        onTap: () => _showEditDialog(foodItem),
      ),
    );
  }

  void _showEditDialog(MenuItem foodItem) {
    final TextEditingController nameController = TextEditingController(
      text: foodItem.name,
    );
    final TextEditingController costPriceController = TextEditingController(
      text: foodItem.costPrice.toStringAsFixed(2),
    );
    final TextEditingController sellingPriceController = TextEditingController(
      text: foodItem.sellingPrice?.toStringAsFixed(2) ?? '',
    );
    final TextEditingController descriptionController = TextEditingController(
      text: foodItem.description ?? '',
    );
    final TextEditingController menuImageUrlController = TextEditingController(
      text: foodItem.menuImageUrl ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        String? selectedCategory = foodItem.category;
        String? selectedCuisine = foodItem.cuisine;
        String? selectedDietary = foodItem.dietaryRequirements;
        bool isAvailable = foodItem.isAvailable;

        return StatefulBuilder(
          builder: (context, setState) {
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
                      controller: costPriceController,
                      decoration: const InputDecoration(
                        labelText: "Cost Price",
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: sellingPriceController,
                      decoration: const InputDecoration(
                        labelText: "Selling Price",
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: "Description",
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: menuImageUrlController,
                      decoration: const InputDecoration(
                        labelText: "Menu Image URL",
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      title: "Food Category",
                      options: _categories,
                      selectedValue: selectedCategory,
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                    _buildDropdown(
                      title: "Cuisine",
                      options: _cuisines,
                      selectedValue: selectedCuisine,
                      onChanged: (value) {
                        setState(() {
                          selectedCuisine = value;
                        });
                      },
                    ),
                    _buildDropdown(
                      title: "Dietary Requirements",
                      options: _dietaryTags,
                      selectedValue: selectedDietary,
                      onChanged: (value) {
                        setState(() {
                          selectedDietary = value;
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Available:"),
                        Switch(
                          value: isAvailable,
                          onChanged: (value) {
                            setState(() {
                              isAvailable = value;
                            });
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
                  onPressed: () async {
                    try {
                      await _databaseService.updateMenuItem(
                        id: foodItem.id,
                        name: nameController.text,
                        costPrice:
                            double.tryParse(costPriceController.text) ?? 0.0,
                        sellingPrice: double.tryParse(
                          sellingPriceController.text,
                        ),
                        description: descriptionController.text,
                        menuImageUrl: menuImageUrlController.text,
                        category: selectedCategory,
                        cuisine: selectedCuisine,
                        dietaryRequirements: selectedDietary,
                        isAvailable: isAvailable,
                      );
                      if (mounted) {
                        Navigator.of(context).pop();
                        setState(() {
                          _menuItemsFuture = _databaseService.getMenuItems();
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Food Successfully Edited"),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text("Error: $e")));
                      }
                    }
                  },
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddFoodDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController costPriceController = TextEditingController();
    final TextEditingController sellingPriceController =
        TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController menuImageUrlController =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        String? selectedCategory;
        String? selectedCuisine;
        String? selectedDietary;
        bool isAvailable = true;

        return StatefulBuilder(
          builder: (context, setState) {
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
                    const SizedBox(height: 8),
                    TextField(
                      controller: costPriceController,
                      decoration: const InputDecoration(
                        labelText: "Cost Price",
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: sellingPriceController,
                      decoration: const InputDecoration(
                        labelText: "Selling Price",
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: "Description",
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: menuImageUrlController,
                      decoration: const InputDecoration(
                        labelText: "Menu Image URL",
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      title: "Food Category",
                      options: _categories,
                      selectedValue: selectedCategory,
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                    _buildDropdown(
                      title: "Cuisine",
                      options: _cuisines,
                      selectedValue: selectedCuisine,
                      onChanged: (value) {
                        setState(() {
                          selectedCuisine = value;
                        });
                      },
                    ),
                    _buildDropdown(
                      title: "Dietary Requirements",
                      options: _dietaryTags,
                      selectedValue: selectedDietary,
                      onChanged: (value) {
                        setState(() {
                          selectedDietary = value;
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Available:"),
                        Switch(
                          value: isAvailable,
                          onChanged: (value) {
                            setState(() {
                              isAvailable = value;
                            });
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
                  onPressed: () async {
                    try {
                      await _databaseService.createMenuItem(
                        name: nameController.text,
                        costPrice:
                            double.tryParse(costPriceController.text) ?? 0.0,
                        sellingPrice: double.tryParse(
                          sellingPriceController.text,
                        ),
                        description: descriptionController.text,
                        menuImageUrl: menuImageUrlController.text,
                        category: selectedCategory,
                        cuisine: selectedCuisine,
                        dietaryRequirements: selectedDietary,
                        isAvailable: isAvailable,
                      );
                      if (mounted) {
                        Navigator.of(context).pop();
                        setState(() {
                          _menuItemsFuture = _databaseService.getMenuItems();
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("New Food Successfully Added"),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text("Error: $e")));
                      }
                    }
                  },
                  child: const Text("Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDropdown({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButton<String?>(
          value: selectedValue,
          hint: Text("Select $title"),
          isExpanded: true,
          items: [null, ...options].map((value) {
            return DropdownMenuItem(value: value, child: Text(value ?? "None"));
          }).toList(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
