import 'package:flutter/material.dart';

/// A reusable statistics card used on the dashboard.
/// Now fully supports Dark/Light theme modes.
class StatsCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  static const Color _gold = Color(0xFFFFD700);

  @override
  Widget build(BuildContext context) {
    // Dynamic colors based on Theme
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final labelColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Container(
      constraints: const BoxConstraints(minWidth: 100),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: cardColor, // <--- Dynamic Background
        borderRadius: BorderRadius.circular(12.0),
        // Keep the gold border, maybe thinner in light mode if preferred, 
        // but 1.6 is fine for signature look.
        border: Border.all(color: _gold, width: 1.6), 
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6.0),
                decoration: BoxDecoration(
                  color: _gold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: _gold, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: textColor, // <--- Dynamic Text
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: TextStyle(
                        color: labelColor, // <--- Dynamic Label
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}