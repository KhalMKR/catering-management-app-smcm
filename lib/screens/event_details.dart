import 'package:flutter/material.dart';

class EventDetailsWidget extends StatelessWidget {
  final String eventName;
  final String date;
  final String time;

  const EventDetailsWidget({super.key, required this.eventName, required this.date, required this.time});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eventName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text('$date • $time', style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}
