import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/database_service.dart';

class EditBookingPage extends StatefulWidget {
  final Booking booking;

  const EditBookingPage({super.key, required this.booking});

  @override
  State<EditBookingPage> createState() => _EditBookingPageState();
}

class _EditBookingPageState extends State<EditBookingPage> {
  final _eventNameCtrl = TextEditingController();
  DateTime? _eventDate;
  TimeOfDay? _eventTime;
  String _eventType = 'Wedding';
  final _locationCtrl = TextEditingController();
  final _paxCtrl = TextEditingController();
  bool _isFullDay = false;

  final _paymentCtrl = TextEditingController();
  String _status = 'pending';

  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    _eventNameCtrl.text = b.eventName;
    _eventDate = b.eventDate.isNotEmpty ? DateTime.tryParse(b.eventDate) : null;
    if (b.eventTime.isNotEmpty) {
      final parts = b.eventTime.split(':');
      if (parts.length >= 2) {
        final h = int.tryParse(parts[0]) ?? 0;
        final m = int.tryParse(parts[1]) ?? 0;
        _eventTime = TimeOfDay(hour: h, minute: m);
      }
    }
    _eventType = b.eventType.isNotEmpty ? b.eventType : 'Wedding';
    _locationCtrl.text = b.eventLocation ?? '';
    if (b.paxCount != null) _paxCtrl.text = b.paxCount.toString();
    _isFullDay = b.isFullDay ?? false;
    _paymentCtrl.text = b.totalPrice.toStringAsFixed(2);
    _status = b.status;
  }

  @override
  void dispose() {
    _eventNameCtrl.dispose();
    _locationCtrl.dispose();
    _paxCtrl.dispose();
    _paymentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _eventTime ?? TimeOfDay.now());
    if (picked != null) setState(() => _eventTime = picked);
  }

  Future<void> _save() async {
    if (_eventNameCtrl.text.trim().isEmpty || _eventDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter event name and date')));
      return;
    }

    final dateStr = _eventDate != null
        ? '${_eventDate!.year.toString().padLeft(4,'0')}-${_eventDate!.month.toString().padLeft(2,'0')}-${_eventDate!.day.toString().padLeft(2,'0')}'
        : '';
    final timeStr = _eventTime != null
        ? '${_eventTime!.hour.toString().padLeft(2,'0')}:${_eventTime!.minute.toString().padLeft(2,'0')}:00'
        : '';

    final pax = int.tryParse(_paxCtrl.text.trim());
    final amount = double.tryParse(_paymentCtrl.text.trim().replaceAll(',', '')) ?? 0.0;

    final Map<String, dynamic> data = {
      'event_name': _eventNameCtrl.text.trim(),
      'event_date': dateStr,
      'event_time': timeStr,
      'event_type': _eventType,
      'event_location': _locationCtrl.text.trim().isNotEmpty ? _locationCtrl.text.trim() : null,
      'pax_count': pax,
      'is_full_day': _isFullDay,
      'total_price': amount,
      'status': _status,
    };

    try {
      final updated = await _db.updateBooking(id: widget.booking.id ?? '', bookingData: data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking updated')));
        Navigator.of(context).pop(updated);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update booking: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _eventNameCtrl, decoration: const InputDecoration(labelText: 'Event name')),
            const SizedBox(height: 8),
            Row(children: [ElevatedButton(onPressed: _pickDate, child: const Text('Pick date')), const SizedBox(width: 8), ElevatedButton(onPressed: _pickTime, child: const Text('Pick time'))]),
            const SizedBox(height: 8),
            if (_eventDate != null) Text('Date: ${_eventDate!.toIso8601String().split('T').first}'),
            if (_eventTime != null) Text('Time: ${_eventTime!.format(context)}'),
            const SizedBox(height: 8),
            TextField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
            const SizedBox(height: 8),
            TextField(controller: _paxCtrl, decoration: const InputDecoration(labelText: 'Pax count'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            SwitchListTile(value: _isFullDay, onChanged: (v)=>setState(()=>_isFullDay=v), title: const Text('Full day')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(value: _eventType, items: const [
              DropdownMenuItem(value: 'Wedding', child: Text('Wedding')),
              DropdownMenuItem(value: 'Corporate', child: Text('Corporate')),
              DropdownMenuItem(value: 'Gathering', child: Text('Gathering')),
            ], onChanged: (v){ if (v!=null) setState(()=>_eventType=v); }, decoration: const InputDecoration(labelText: 'Event type')),
            const SizedBox(height: 12),
            TextField(controller: _paymentCtrl, decoration: const InputDecoration(labelText: 'Total price'), keyboardType: TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(value: _status, items: const [
              DropdownMenuItem(value: 'pending', child: Text('Pending')),
              DropdownMenuItem(value: 'paid', child: Text('Paid')),
              DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
            ], onChanged: (v){ if (v!=null) setState(()=>_status=v); }, decoration: const InputDecoration(labelText: 'Status')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
