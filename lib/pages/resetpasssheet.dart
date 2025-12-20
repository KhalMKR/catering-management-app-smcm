import 'package:flutter/material.dart';

class ResetPassSheet extends StatelessWidget {
  const ResetPassSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            "Reset Password",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text("Enter your email address to receive a reset link."),
          const SizedBox(height: 20),
          TextField(
            decoration: InputDecoration(labelText: 'Email address'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Dummy action for sending reset link
                print('Reset link sent');
                Navigator.pop(context); // Close the sheet after sending
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: Text("Send Reset Link"),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
