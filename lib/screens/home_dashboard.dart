import 'package:catering_management_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import '../widgets/stats_widget.dart'; // We import your brick
import 'add_booking_screen.dart'; // Import the Add Booking screen

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  int _selectedIndex = 0;

  void logout() async {
    try {
      await authService.value.logOut();
    } catch (e) {
      // Handle logout error
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = authService.value.currentUser?.uid;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: userId != null
            ? FutureBuilder(
                future: authService.value.getUserProfile(userId),
                builder: (context, snapshot) {
                  String displayName = 'User';
                  if (snapshot.hasData && snapshot.data != null) {
                    displayName = snapshot.data!.fullName;
                  }
                  return Text(
                    "Hi, $displayName",
                    style: TextStyle(color: Color(0xFFFFD700)),
                  );
                },
              )
            : Text("Hi, User", style: TextStyle(color: Color(0xFFFFD700))),
        actions: [
          // This is your Notification Bell with a red dot
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications, color: Color(0xFFFFD700)),
                onPressed: () {},
              ),
              Positioned(
                right: 11,
                top: 11,
                child: CircleAvatar(radius: 6, backgroundColor: Colors.red),
              ),
            ],
          ),
          // Added logout button
          IconButton(
            icon: Icon(Icons.logout, color: Color(0xFFFFD700)),
            onPressed: logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Overview",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 15),

            // Here we use the StatsCard "bricks"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatsCard(title: "Revenue", value: "RM 4k", icon: Icons.money),
                StatsCard(title: "Events", value: "12", icon: Icons.event),
                StatsCard(title: "Pending", value: "5", icon: Icons.timer),
              ],
            ),

            SizedBox(height: 30),
            Text(
              "Today's Timeline",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            // This is your activity timeline
            Expanded(
              child: ListView(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.radio_button_checked,
                      color: Colors.orange,
                    ),
                    title: Text("09:00 AM - Kitchen Prep"),
                    subtitle: Text("Status: In Progress"),
                  ),
                  ListTile(
                    leading: Icon(Icons.radio_button_off),
                    title: Text("12:00 PM - Delivery to UNIMAS"),
                    subtitle: Text("Status: Pending"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigates to the Add Booking screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddBookingScreen()),
          );
        },
        backgroundColor: const Color(0xFFFF7D54),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFFF7D54),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Clients'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}
