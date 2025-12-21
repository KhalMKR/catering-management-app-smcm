import 'package:flutter/material.dart';

class AddBookingScreen extends StatelessWidget {
  const AddBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Booking", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text("Fill in the event details for Puan Azlin below:"),
            const SizedBox(height: 20),
            // Example input field
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Event Location',
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // This will eventually call your DatabaseService.createFullBooking
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text("Save Booking"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
