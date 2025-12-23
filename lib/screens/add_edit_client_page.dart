import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/client_model.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class AddEditClientPage extends StatefulWidget {
  final Client? client;

  const AddEditClientPage({super.key, this.client});

  @override
  _AddEditClientPageState createState() => _AddEditClientPageState();
}

class _AddEditClientPageState extends State<AddEditClientPage> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _phoneNo;
  late String _email;
  late String _address;
  late bool _isVip;
  String? _allergens;
  List<String> _preferences = [];
  final TextEditingController _preferenceController = TextEditingController();
  bool _isLoading = false;
  final _databaseService = DatabaseService();

  bool get _isUserAuthenticated => FirebaseAuth.instance.currentUser != null;

  @override
  void initState() {
    super.initState();
    _name = widget.client?.name ?? '';
    _phoneNo = widget.client?.phoneNo ?? '';
    _email = widget.client?.email ?? '';
    _address = widget.client?.address ?? '';
    _isVip = widget.client?.isVip ?? false;
    _allergens = widget.client?.allergens;
    _preferences = widget.client?.preferences ?? [];
  }

  @override
  void dispose() {
    _preferenceController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    // Check if user is authenticated first
    if (!_isUserAuthenticated) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in first to add clients'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      return;
    }
    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
    });

    try {
      Client savedClient;

      if (widget.client == null) {
        // Create new client
        savedClient = await _databaseService.createClient(
          name: _name,
          phoneNo: _phoneNo,
          email: _email.isEmpty ? null : _email,
          address: _address.isEmpty ? null : _address,
          isVip: _isVip,
          allergens: _allergens,
          preferences: _preferences,
        );
      } else {
        // Update existing client
        savedClient = await _databaseService.updateClient(
          id: widget.client!.id,
          name: _name,
          phoneNo: _phoneNo,
          email: _email.isEmpty ? null : _email,
          address: _address.isEmpty ? null : _address,
          isVip: _isVip,
          allergens: _allergens,
          preferences: _preferences,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.client == null
                  ? 'Client added successfully'
                  : 'Client updated successfully',
            ),
            backgroundColor: AppTheme.primaryGold,
          ),
        );
        Navigator.of(context).pop(savedClient);
      }
    } catch (e) {
      if (mounted) {
        final errorMessage = e.toString().contains('not authenticated')
            ? 'Please log in first to add clients'
            : 'Error: ${e.toString()}';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.client == null ? 'Add Client' : 'Edit Client'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: AppTheme.primaryGold),
            onPressed: _isLoading ? null : _saveForm,
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: <Widget>[
                    _buildTextFormField(
                      label: 'Name',
                      initialValue: _name,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter a name.'
                          : null,
                      onSaved: (value) => _name = value!,
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      label: 'Phone Number',
                      initialValue: _phoneNo,
                      keyboardType: TextInputType.phone,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter a phone number.'
                          : null,
                      onSaved: (value) => _phoneNo = value!,
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      label: 'Email (optional)',
                      initialValue: _email,
                      keyboardType: TextInputType.emailAddress,
                      onSaved: (value) => _email = value ?? '',
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      label: 'Address (optional)',
                      initialValue: _address,
                      onSaved: (value) => _address = value ?? '',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      label: 'Allergens (optional)',
                      initialValue: _allergens,
                      onSaved: (value) => _allergens = value,
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text(
                        'VIP Client',
                        style: TextStyle(color: Colors.white),
                      ),
                      value: _isVip,
                      onChanged: (bool value) {
                        setState(() {
                          _isVip = value;
                        });
                      },
                      activeColor: AppTheme.primaryGold,
                      tileColor: AppTheme.cardGrey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Preferences',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildPreferencesInput(),
                    const SizedBox(height: 12),
                    _buildPreferencesList(),
                  ],
                ),
              ),
            ),
    );
  }

  TextFormField _buildTextFormField({
    required String label,
    String? initialValue,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String?)? onSaved,
    int maxLines = 1,
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: AppTheme.cardGrey,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.primaryGold),
        ),
      ),
      validator: validator,
      onSaved: onSaved,
    );
  }

  Widget _buildPreferencesInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _preferenceController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Add a preference',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AppTheme.cardGrey,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _addPreference,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGold,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Icon(Icons.add, color: Colors.black),
        ),
      ],
    );
  }

  Widget _buildPreferencesList() {
    if (_preferences.isEmpty) {
      return const Text(
        'No preferences added yet',
        style: TextStyle(color: Colors.white38, fontSize: 12),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _preferences.map((preference) {
        return Chip(
          label: Text(preference),
          labelStyle: const TextStyle(color: Colors.black),
          backgroundColor: AppTheme.primaryGold,
          onDeleted: () {
            setState(() {
              _preferences.remove(preference);
            });
          },
          deleteIcon: const Icon(Icons.close, size: 18, color: Colors.black),
        );
      }).toList(),
    );
  }

  void _addPreference() {
    final preference = _preferenceController.text.trim();
    if (preference.isNotEmpty && !_preferences.contains(preference)) {
      setState(() {
        _preferences.add(preference);
        _preferenceController.clear();
      });
    }
  }
}
