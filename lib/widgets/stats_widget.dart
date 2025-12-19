import 'package:flutter/material.dart';

class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  // We ask for title, value, and icon whenever we use this brick
  const StatsCard({super.key, required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black, // Background is black
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xFFFFD700), width: 1.5), // Gold border
      ),
      child: Column(
        children: [
          Icon(icon, color: Color(0xFFFFD700)), // Gold icon
          SizedBox(height: 5),
          Text(value, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(color: Colors.grey, fontSize: 10)),
        ],
      ),
    );
  }
}