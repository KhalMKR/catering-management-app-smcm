import 'package:flutter/material.dart';
// No external date package required; use simple formatting
import '../services/database_service.dart';
import '../models/client_model.dart';
import '../models/booking_item_model.dart';
import '../widgets/booking_items_selector.dart';

class BookingWizardPage extends StatefulWidget {
  const BookingWizardPage({super.key});

  @override
  State<BookingWizardPage> createState() => _BookingWizardPageState();
}

class _BookingWizardPageState extends State<BookingWizardPage> {
  int _step = 0;

  // Step 1 - Event
  final _eventNameCtrl = TextEditingController();
  DateTime? _eventDate;
  TimeOfDay? _eventTime;
  String _eventType = 'Wedding';
  final _eventLocationCtrl = TextEditingController();
  final _paxCtrl = TextEditingController();
  bool _isFullDay = false;

  // Step 2 - Client
  final _clientNameCtrl = TextEditingController();
  final _clientPhoneCtrl = TextEditingController();
  final _searchClientCtrl = TextEditingController();
  List<Client> _allClients = [];
  List<Client> _filteredClients = [];
  Client? _selectedClient;

  // Step 3 - Menu (lightweight placeholder)
  String _cuisine = '';
  String _beverages = '';
  String _allergens = '';
  List<BookingItem> _bookingItems = [];

  // Step 4 - Payment
  String _paymentMethod = 'Credit Card';
  final _paymentAmountCtrl = TextEditingController();

  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    _loadClients();
    _searchClientCtrl.addListener(_filterClientSearch);
  }

  @override
  void dispose() {
    _eventNameCtrl.dispose();
    _eventLocationCtrl.dispose();
    _paxCtrl.dispose();
    _clientNameCtrl.dispose();
    _clientPhoneCtrl.dispose();
    _searchClientCtrl.dispose();
    _paymentAmountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadClients() async {
    final clients = await _db.getClients();
    if (mounted)
      setState(() {
        _allClients = clients;
        _filteredClients = List.from(clients);
      });
  }

  void _filterClientSearch() {
    final q = _searchClientCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _filteredClients = List.from(_allClients);
      });
      return;
    }
    setState(() {
      _filteredClients = _allClients
          .where(
            (c) => c.name.toLowerCase().contains(q) || c.phoneNo.contains(q),
          )
          .toList();
    });
  }

  String _normalizePhone(String p) {
    return p.replaceAll(RegExp(r"[^0-9]"), '');
  }

  void _next() {
    // Validate required fields per step
    if (_step == 0) {
      if (_eventNameCtrl.text.trim().isEmpty ||
          _eventDate == null ||
          _eventTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter event name, date and time'),
          ),
        );
        return;
      }
    }

    if (_step == 1) {
      if ((_selectedClient == null) &&
          (_clientNameCtrl.text.trim().isEmpty ||
              _clientPhoneCtrl.text.trim().isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please enter client name and phone number or select an existing client',
            ),
          ),
        );
        return;
      }
    }

    if (_step < 3)
      setState(() => _step++);
    else
      _showConfirmationDialog();
  }

  void _back() {
    if (_step > 0)
      setState(() => _step--);
    else
      Navigator.of(context).pop();
  }

  void _showConfirmationDialog() {
    final dateStr = _eventDate != null
        ? '${_eventDate!.year.toString().padLeft(4, '0')}-${_eventDate!.month.toString().padLeft(2, '0')}-${_eventDate!.day.toString().padLeft(2, '0')}'
        : '';
    final timeStr = _eventTime?.format(context) ?? '';
    final clientName = _clientNameCtrl.text.trim();
    final clientPhone = _clientPhoneCtrl.text.trim();
    final amountText = _paymentAmountCtrl.text.trim();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm booking'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Event: ${_eventNameCtrl.text.trim()}'),
            Text('When: $dateStr ${timeStr.isNotEmpty ? 'at $timeStr' : ''}'),
            Text('Type: $_eventType'),
            const SizedBox(height: 8),
            Text('Client: $clientName'),
            Text('Phone: $clientPhone'),
            const SizedBox(height: 8),
            Text(
              'Menu: ${_cuisine.isNotEmpty ? _cuisine : '—'} / ${_beverages.isNotEmpty ? _beverages : '—'}',
            ),
            Text('Items: ${_bookingItems.length} item(s) added'),
            Text('Allergens: ${_allergens.isNotEmpty ? _allergens : '—'}'),
            const SizedBox(height: 8),
            Text(
              'Location: ${_eventLocationCtrl.text.isNotEmpty ? _eventLocationCtrl.text : '—'}',
            ),
            Text('Pax: ${_paxCtrl.text.isNotEmpty ? _paxCtrl.text : '—'}'),
            Text('Full day: ${_isFullDay ? 'Yes' : 'No'}'),
            const SizedBox(height: 8),
            Text(
              'Payment: ${amountText.isNotEmpty ? amountText : '0.00'} (${_paymentMethod.replaceAll('_', ' ')})',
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
              Navigator.of(ctx).pop();
              _submit();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 0)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _eventTime = picked);
  }

  Future<void> _submit() async {
    final dateStr = _eventDate != null
        ? '${_eventDate!.year.toString().padLeft(4, '0')}-${_eventDate!.month.toString().padLeft(2, '0')}-${_eventDate!.day.toString().padLeft(2, '0')}'
        : '';
    // Format time as HH:MM:SS (24-hour) for DB `time` column
    final timeStr = _eventTime != null
        ? '${_eventTime!.hour.toString().padLeft(2, '0')}:${_eventTime!.minute.toString().padLeft(2, '0')}:00'
        : '';
    // 1) Ensure client exists (find by phone or create)
    try {
      // Resolve client: either selected from search or find/create by phone
      Client? client = _selectedClient;
      final phone = _normalizePhone(_clientPhoneCtrl.text.trim());
      if (client == null) {
        // try lookup by normalized phone
        client = await _db.getClientByPhone(phone);
      }
      if (client == null) {
        client = await _db.createClient(
          name: _clientNameCtrl.text.trim(),
          phoneNo: phone,
          address: null,
        );
      }

      // parse payment amount
      double amount = 0.0;
      final amtText = _paymentAmountCtrl.text.trim();
      if (amtText.isNotEmpty) {
        amount = double.tryParse(amtText.replaceAll(',', '')) ?? 0.0;
      }

      // Only include columns that exist in the `bookings` table.
      final int? pax = int.tryParse(_paxCtrl.text.trim());
      final bookingData = {
        'event_name': _eventNameCtrl.text.trim(),
        'event_date': dateStr,
        'event_time': timeStr,
        'event_type': _eventType,
        'allergens': _allergens,
        'status': amount > 0 ? 'paid' : 'pending',
        'total_price': amount,
        'client_id': client.id,
        'payment_method': _paymentMethod,
        'event_location': _eventLocationCtrl.text.trim().isNotEmpty
            ? _eventLocationCtrl.text.trim()
            : null,
        'pax_count': pax,
        'is_full_day': _isFullDay,
      };

      // Convert BookingItem objects to JSON format for database insertion
      final items = _bookingItems.map((item) {
        final itemData = <String, dynamic>{'quantity': item.quantity};

        if (item.menuItemsId != null) {
          itemData['menu_items_id'] = item.menuItemsId;
        }

        if (item.allergyNotes != null) {
          itemData['allergy_notes'] = item.allergyNotes;
        }

        // Add pax to each booking item
        if (pax != null) {
          itemData['quantity'] = pax;
        }

        return itemData;
      }).toList();

      await _db.createFullBooking(bookingData: bookingData, items: items);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Booking created')));
        Navigator.of(context).pop();
      }
      return;
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create client/booking: $e')),
        );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Booking')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Stepper(
            currentStep: _step,
            onStepContinue: _next,
            onStepCancel: _back,
            steps: [
              Step(
                title: const Text('Event'),
                content: Column(
                  children: [
                    TextField(
                      controller: _eventNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Event name',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _pickDate,
                          child: const Text('Pick date'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _pickTime,
                          child: const Text('Pick time'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Show chosen date/time
                    if (_eventDate != null || _eventTime != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'Selected: ${_eventDate != null ? '${_eventDate!.year}-${_eventDate!.month.toString().padLeft(2, '0')}-${_eventDate!.day.toString().padLeft(2, '0')}' : 'No date'} ${_eventTime != null ? 'at ${_eventTime!.format(context)}' : ''}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _eventLocationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Event location',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _paxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Pax count'),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: _isFullDay,
                      onChanged: (v) => setState(() => _isFullDay = v),
                      title: const Text('Full day event'),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _eventType,
                      items: const [
                        DropdownMenuItem(
                          value: 'Wedding',
                          child: Text('Wedding'),
                        ),
                        DropdownMenuItem(
                          value: 'Corporate',
                          child: Text('Corporate'),
                        ),
                        DropdownMenuItem(
                          value: 'Gathering',
                          child: Text('Gathering'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _eventType = v);
                      },
                      decoration: const InputDecoration(
                        labelText: 'Event type',
                      ),
                    ),
                  ],
                ),
              ),

              Step(
                title: const Text('Client'),
                content: Column(
                  children: [
                    // Search existing clients
                    TextField(
                      controller: _searchClientCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Search existing clients (name or phone)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 120,
                      child: _filteredClients.isEmpty
                          ? const Center(
                              child: Text(
                                'No matching clients',
                                style: TextStyle(color: Colors.white70),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _filteredClients.length,
                              itemBuilder: (context, idx) {
                                final c = _filteredClients[idx];
                                final isSelected = _selectedClient?.id == c.id;
                                return ListTile(
                                  tileColor: isSelected
                                      ? Colors.grey[800]
                                      : null,
                                  title: Text(
                                    c.name,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  subtitle: Text(
                                    c.phoneNo,
                                    style: const TextStyle(
                                      color: Colors.white60,
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.green,
                                        )
                                      : null,
                                  onTap: () {
                                    setState(() {
                                      _selectedClient = c;
                                      _clientNameCtrl.text = c.name;
                                      _clientPhoneCtrl.text = c.phoneNo;
                                    });
                                  },
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 8),
                    TextField(
                      controller: _clientNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Client name',
                      ),
                    ),
                    TextField(
                      controller: _clientPhoneCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tip: select an existing client above to reuse their record',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Step(
                title: const Text('Menu'),
                content: SingleChildScrollView(
                  child: Column(
                    children: [
                      BookingItemsSelector(
                        selectedItems: _bookingItems,
                        onItemsChanged: (items) {
                          setState(() => _bookingItems = items);
                        },
                      ),
                      const SizedBox(height: 24),
                      const Divider(color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        'Step 2: Add Menu Details (Optional)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => _cuisine = v,
                        decoration: const InputDecoration(labelText: 'Cuisine'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => _beverages = v,
                        decoration: const InputDecoration(
                          labelText: 'Beverages',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => _allergens = v,
                        decoration: const InputDecoration(
                          labelText: 'Allergens',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Step(
                title: const Text('Payment'),
                content: Column(
                  children: [
                    TextField(
                      controller: _paymentAmountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Payment amount (e.g. 1200.00)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    RadioListTile<String>(
                      value: 'Credit Card',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                      title: const Text('Credit Card'),
                    ),
                    RadioListTile<String>(
                      value: 'Online Banking',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                      title: const Text('Online Banking'),
                    ),
                    RadioListTile<String>(
                      value: 'QR',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                      title: const Text('QR'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
