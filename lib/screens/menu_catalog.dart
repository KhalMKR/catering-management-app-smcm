import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/menu_item_model.dart';
import '../services/database_service.dart';
import '../services/image_service.dart';
import '../theme/app_theme.dart';

class MenuCatalog extends StatefulWidget {
  const MenuCatalog({super.key});

  @override
  State<MenuCatalog> createState() => _MenuCatalogState();
}

class _MenuCatalogState extends State<MenuCatalog> {
  final DatabaseService _databaseService = DatabaseService();
  final ImageService _imageService = ImageService();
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
      appBar: AppBar(title: const Text('Menu Catalog')),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: FutureBuilder<List<MenuItem>>(
        future: _menuItemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            );
          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return Center(
              child: Text(
                'No menu items found',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            );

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
      child: Column(
        children: [
          // Image with placeholder fallback
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            child:
                foodItem.menuImageUrl != null &&
                    foodItem.menuImageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4),
                    ),
                    child: Image.network(
                      foodItem.menuImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildImagePlaceholder(),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                            color: AppTheme.primaryGold,
                          ),
                        );
                      },
                    ),
                  )
                : _buildImagePlaceholder(),
          ),
          ListTile(
            title: Text(
              foodItem.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Cost: RM${foodItem.costPrice.toStringAsFixed(2)}",
                  style: TextStyle(color: subTextColor),
                ),
                if (foodItem.sellingPrice != null)
                  Text(
                    "Selling: RM${foodItem.sellingPrice!.toStringAsFixed(2)}",
                    style: TextStyle(color: subTextColor),
                  ),
                if (foodItem.category != null)
                  Text(
                    "Cat: ${foodItem.category}",
                    style: TextStyle(color: subTextColor),
                  ),
                Text(
                  foodItem.isAvailable
                      ? 'Status: Available'
                      : 'Status: Unavailable',
                  style: TextStyle(color: subTextColor),
                ),
              ],
            ),
            onTap: () => _showEditDialog(foodItem),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit, color: AppTheme.primaryGold),
                  onPressed: () => _showEditDialog(foodItem),
                ),
                IconButton(
                  tooltip: foodItem.isAvailable
                      ? 'Mark unavailable'
                      : 'Mark available',
                  icon: Icon(
                    foodItem.isAvailable
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: foodItem.isAvailable ? Colors.orange : Colors.green,
                  ),
                  onPressed: () => _toggleAvailability(foodItem),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddFoodDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController costPriceController = TextEditingController();
    final TextEditingController sellingPriceController =
        TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    File? selectedImageFile;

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
              backgroundColor: Theme.of(context).cardColor,
              title: Text(
                "Add Food Item",
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Image preview and picker
                    GestureDetector(
                      onTap: () => _showImageSourceSheet(
                        onImageSelected: (file) {
                          setState(() => selectedImageFile = file);
                        },
                      ),
                      child: Container(
                        width: 200,
                        height: 150,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.primaryGold),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: selectedImageFile != null
                            ? Image.file(selectedImageFile!, fit: BoxFit.cover)
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate,
                                      color: AppTheme.primaryGold,
                                      size: 32,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tap to add image',
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField("Name", nameController),
                    const SizedBox(height: 8),
                    _buildTextField(
                      "Cost Price",
                      costPriceController,
                      isNumber: true,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      "Selling Price",
                      sellingPriceController,
                      isNumber: true,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField("Description", descriptionController),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      "Category",
                      _categories,
                      selectedCategory,
                      (v) => setState(() => selectedCategory = v),
                    ),
                    _buildDropdown(
                      "Cuisine Type",
                      _cuisines,
                      selectedCuisine,
                      (v) => setState(() => selectedCuisine = v),
                    ),
                    _buildDietarySelector(
                      selectedDietary,
                      (v) => setState(() => selectedDietary = v),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Available",
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        Switch(
                          value: isAvailable,
                          activeColor: AppTheme.primaryGold,
                          onChanged: (v) => setState(() => isAvailable = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      String? imageUrl;

                      // Upload image if selected
                      if (selectedImageFile != null) {
                        imageUrl = await _imageService.uploadMenuImage(
                          imageFile: selectedImageFile!,
                          userId: _databaseService.currentUserId ?? 'unknown',
                        );
                        if (imageUrl == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Failed to upload image"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                      }

                      await _databaseService.createMenuItem(
                        name: nameController.text,
                        costPrice:
                            double.tryParse(costPriceController.text) ?? 0.0,
                        sellingPrice: double.tryParse(
                          sellingPriceController.text,
                        ),
                        description: descriptionController.text,
                        menuImageUrl: imageUrl,
                        category: selectedCategory,
                        cuisine: selectedCuisine,
                        dietaryRequirements: selectedDietary,
                        isAvailable: isAvailable,
                      );

                      if (mounted) {
                        Navigator.pop(context);
                        _refreshMenu();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Item Added!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text("Error: $e")));
                    }
                  },
                  child: const Text(
                    "Add",
                    style: TextStyle(color: AppTheme.primaryGold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditDialog(MenuItem foodItem) {
    final TextEditingController nameController = TextEditingController(
      text: foodItem.name,
    );
    final TextEditingController costPriceController = TextEditingController(
      text: foodItem.costPrice.toString(),
    );
    final TextEditingController sellingPriceController = TextEditingController(
      text: foodItem.sellingPrice?.toString() ?? '',
    );
    final TextEditingController descriptionController = TextEditingController(
      text: foodItem.description ?? '',
    );
    File? selectedImageFile;

    String? selectedCategory = foodItem.category;
    String? selectedCuisine = foodItem.cuisine;
    String? selectedDietary = foodItem.dietaryRequirements;
    bool isAvailable = foodItem.isAvailable;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              title: Text(
                "Edit Food Item",
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Image preview and picker
                    GestureDetector(
                      onTap: () => _showImageSourceSheet(
                        onImageSelected: (file) {
                          setState(() => selectedImageFile = file);
                        },
                      ),
                      child: Container(
                        width: 200,
                        height: 150,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.primaryGold),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: selectedImageFile != null
                            ? Image.file(selectedImageFile!, fit: BoxFit.cover)
                            : foodItem.menuImageUrl != null &&
                                  foodItem.menuImageUrl!.isNotEmpty
                            ? Image.network(
                                foodItem.menuImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildImagePlaceholder(),
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                          color: AppTheme.primaryGold,
                                        ),
                                      );
                                    },
                              )
                            : _buildImagePlaceholder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField("Name", nameController),
                    const SizedBox(height: 8),
                    _buildTextField(
                      "Cost Price",
                      costPriceController,
                      isNumber: true,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      "Selling Price",
                      sellingPriceController,
                      isNumber: true,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField("Description", descriptionController),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      "Category",
                      _categories,
                      selectedCategory,
                      (v) => setState(() => selectedCategory = v),
                    ),
                    _buildDropdown(
                      "Cuisine Type",
                      _cuisines,
                      selectedCuisine,
                      (v) => setState(() => selectedCuisine = v),
                    ),
                    _buildDietarySelector(
                      selectedDietary,
                      (v) => setState(() => selectedDietary = v),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Available",
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        Switch(
                          value: isAvailable,
                          activeColor: AppTheme.primaryGold,
                          onChanged: (v) => setState(() => isAvailable = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      String? imageUrl = foodItem.menuImageUrl;

                      // Upload new image if selected
                      if (selectedImageFile != null) {
                        imageUrl = await _imageService.uploadMenuImage(
                          imageFile: selectedImageFile!,
                          userId: _databaseService.currentUserId ?? 'unknown',
                        );
                        if (imageUrl == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Failed to upload image"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                      }

                      await _databaseService.updateMenuItem(
                        id: foodItem.id,
                        name: nameController.text,
                        costPrice:
                            double.tryParse(costPriceController.text) ??
                            foodItem.costPrice,
                        sellingPrice: double.tryParse(
                          sellingPriceController.text,
                        ),
                        description: descriptionController.text,
                        menuImageUrl: imageUrl,
                        category: selectedCategory,
                        cuisine: selectedCuisine,
                        dietaryRequirements: selectedDietary,
                        isAvailable: isAvailable,
                      );

                      if (mounted) {
                        Navigator.pop(context);
                        _refreshMenu();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Item Updated!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text("Error: $e")));
                    }
                  },
                  child: const Text(
                    "Save",
                    style: TextStyle(color: AppTheme.primaryGold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(MenuItem foodItem) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Delete Item',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        content: Text(
          'Are you sure you want to delete "${foodItem.name}"?',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                final deleted = await _databaseService.deleteMenuItem(
                  foodItem.id,
                );
                if (mounted) {
                  Navigator.pop(context);
                  _refreshMenu();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        deleted
                            ? 'Item Deleted'
                            : 'Item in use; marked unavailable',
                      ),
                      backgroundColor: deleted
                          ? Colors.redAccent
                          : Colors.orange,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleAvailability(MenuItem foodItem) async {
    try {
      await _databaseService.updateMenuItem(
        id: foodItem.id,
        name: foodItem.name,
        costPrice: foodItem.costPrice,
        sellingPrice: foodItem.sellingPrice,
        description: foodItem.description,
        menuImageUrl: foodItem.menuImageUrl,
        category: foodItem.category,
        cuisine: foodItem.cuisine,
        dietaryRequirements: foodItem.dietaryRequirements,
        isAvailable: !foodItem.isAvailable,
      );
      if (mounted) {
        _refreshMenu();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              !foodItem.isAvailable
                  ? 'Item marked available'
                  : 'Item marked unavailable',
            ),
            backgroundColor: !foodItem.isAvailable
                ? Colors.green
                : Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Widget _buildImagePlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, size: 56, color: Colors.grey[600]),
          const SizedBox(height: 8),
          Text(
            'No Image',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium?.color,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppTheme.primaryGold),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String title,
    List<String> options,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        DropdownButton<String?>(
          value: selectedValue,
          isExpanded: true,
          dropdownColor: Theme.of(context).cardColor,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          items: [null, ...options]
              .map(
                (val) =>
                    DropdownMenuItem(value: val, child: Text(val ?? "None")),
              )
              .toList(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  void _showImageSourceSheet({required Function(File) onImageSelected}) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final pickedFile = await _imageService.pickImage(
                  source: ImageSource.camera,
                );
                if (pickedFile != null) {
                  onImageSelected(File(pickedFile.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final pickedFile = await _imageService.pickImage(
                  source: ImageSource.gallery,
                );
                if (pickedFile != null) {
                  onImageSelected(File(pickedFile.path));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDietarySelector(
    String? selectedDietary,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dietary Requirements',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _dietaryTags.map((tag) {
            final isSelected = selectedDietary == tag;
            return FilterChip(
              label: Text(tag),
              selected: isSelected,
              onSelected: (selected) {
                onChanged(selected ? tag : null);
              },
              selectedColor: AppTheme.primaryGold,
              labelStyle: TextStyle(color: isSelected ? Colors.black : null),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
