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
}
