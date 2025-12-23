import 'package:flutter/material.dart';
import '../models/client_model.dart';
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
  late bool _isVip;
  String? _allergens;

  @override
  void initState() {
    super.initState();
    _name = widget.client?.name ?? '';
    _phoneNo = widget.client?.phoneNo ?? '';
    _isVip = widget.client?.isVip ?? false;
    _allergens = widget.client?.allergens;
  }

  void _saveForm() {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      return;
    }
    _formKey.currentState!.save();

    // Create a new client object with a temporary ID
    final newClient = Client(
      id: DateTime.now().toString(), // In a real app, the backend provides this
      name: _name,
      phoneNo: _phoneNo,
      isVip: _isVip,
      allergens: _allergens,
    );
    
    // Pass the new client back to the previous screen
    Navigator.of(context).pop(newClient);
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
            onPressed: _saveForm,
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: <Widget>[
              _buildTextFormField(
                label: 'Name',
                initialValue: _name,
                validator: (value) => value == null || value.isEmpty ? 'Please enter a name.' : null,
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                label: 'Phone Number',
                initialValue: _phoneNo,
                keyboardType: TextInputType.phone,
                validator: (value) => value == null || value.isEmpty ? 'Please enter a phone number.' : null,
                onSaved: (value) => _phoneNo = value!,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                label: 'Allergens (optional)',
                initialValue: _allergens,
                onSaved: (value) => _allergens = value,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('VIP Client', style: TextStyle(color: Colors.white)),
                value: _isVip,
                onChanged: (bool value) {
                  setState(() {
                    _isVip = value;
                  });
                },
                activeColor: AppTheme.primaryGold,
                tileColor: AppTheme.cardGrey,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: AppTheme.cardGrey,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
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