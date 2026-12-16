import 'package:flutter/material.dart';

class EventDetailsWidget extends StatelessWidget {
  final String eventName;
  final String date;
  final String time;
  // SIMULATED CR-03 — accepts optional stored allergens without breaking existing callers
  final String? allergens;

  const EventDetailsWidget({
    super.key,
    required this.eventName,
    required this.date,
    required this.time,
    this.allergens,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasAllergens =
        allergens != null && allergens!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eventName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text('$date • $time', style: const TextStyle(color: Colors.white70)),
        // SIMULATED CR-03 — conditionally renders allergens warning banner when non-empty
        if (hasAllergens) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.2),
              border: Border.all(color: Colors.redAccent),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Allergens: ${allergens!.trim()}',
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
