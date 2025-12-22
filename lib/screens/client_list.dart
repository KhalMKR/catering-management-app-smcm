import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../models/client_model.dart';

// Helper class to combine client data for easier filtering
class ClientData {
  final Client client;
  final Map<String, dynamic> extraData;

  ClientData({required this.client, required this.extraData});
}

class ClientList extends StatefulWidget {
  const ClientList({super.key});

  @override
  State<ClientList> createState() => _ClientListState();
}

class _ClientListState extends State<ClientList> {
  // Original source data (remains unchanged)
  final List<ClientData> _fullClientList = [];

  // State for the filtered list that is displayed on the screen
  List<ClientData> _filteredClients = [];

  // State for search and filtering
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All Clients';

  @override
  void initState() {
    super.initState();
    // Initialize the combined data list
    _initializeClientData();
    // Start listening to search input
    _searchController.addListener(_filterClients);
  }

  void _initializeClientData() {
    final List<Client> dummyClients = [
      Client(
        id: '1',
        name: 'Amanda Richardson',
        phoneNo: '+60123456789',
        isVip: true,
      ),
      Client(
        id: '2',
        name: 'Alex Thompson',
        phoneNo: '+60198765432',
        isVip: false,
      ),
      Client(
        id: '3',
        name: 'Anthony Martinez',
        phoneNo: '+60111223344',
        isVip: true,
      ),
      Client(
        id: '4',
        name: 'Barbara Wilson',
        phoneNo: '+60155667788',
        isVip: false,
      ),
    ];
    final List<Map<String, dynamic>> extraData = [
      {
        'event': 'Corporate Events',
        'orders': 12,
        'date': 'Dec 15',
        'isActive': true,
      },
      {'event': 'Weddings', 'orders': 3, 'date': 'Nov 28', 'isActive': false},
      {
        'event': 'Birthday Parties',
        'orders': 8,
        'date': 'Dec 30',
        'isActive': true,
      },
      {
        'event': 'Family Gatherings',
        'orders': 5,
        'date': 'Oct 10',
        'isActive': false,
      },
    ];

    // Combine the two lists into one
    for (int i = 0; i < dummyClients.length; i++) {
      _fullClientList.add(
        ClientData(client: dummyClients[i], extraData: extraData[i]),
      );
    }

    // Initially, the filtered list is the full list
    setState(() {
      _filteredClients = List.from(_fullClientList);
    });
  }

  void _filterClients() {
    List<ClientData> results = List.from(_fullClientList);
    final String query = _searchController.text.toLowerCase();

    // 1. Apply the chip filter
    if (_selectedFilter == 'VIP' || _selectedFilter == 'Favorites') {
      results = results.where((data) => data.client.isVip).toList();
    } else if (_selectedFilter == 'Recent') {
      results = results.where((data) => data.extraData['isActive']).toList();
    }

    // 2. Apply the search query
    if (query.isNotEmpty) {
      results = results.where((data) {
        return data.client.name.toLowerCase().contains(query);
      }).toList();
    }

    setState(() {
      _filteredClients = results;
    });
  }

  void _updateFilter(String newFilter) {
    setState(() {
      _selectedFilter = newFilter;
    });
    // Re-run the filtering logic with the new chip selection
    _filterClients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Clients"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryGold),
            onPressed: () {},
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          _buildSearchBar(),
          _buildStatsHeader(),
          _buildFilterChips(),
          Expanded(
            child: _filteredClients.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    itemCount: _filteredClients.length,
                    separatorBuilder: (context, index) => Divider(
                      color: Colors.grey.shade800,
                      height: 1,
                      indent: 80,
                      endIndent: 16,
                    ),
                    itemBuilder: (context, index) {
                      final clientData = _filteredClients[index];
                      return _buildNewClientListItem(
                        clientData.client,
                        clientData.extraData,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No clients found.',
        style: TextStyle(color: Colors.white54, fontSize: 16),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search clients...',
          hintStyle: const TextStyle(color: Colors.white54),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          filled: true,
          fillColor: AppTheme.cardGrey,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All Clients', 'VIP', 'Recent', 'Favorites'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: filters.map((label) {
          final bool isSelected = _selectedFilter == label;
          return ActionChip(
            label: Text(label),
            labelStyle: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
            ),
            backgroundColor: isSelected
                ? AppTheme.primaryGold
                : AppTheme.cardGrey,
            onPressed: () => _updateFilter(label),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildStatCard("Total Clients", "247", Colors.orange.shade800),
          const SizedBox(width: 12),
          _buildStatCard("Active This Month", "89", Colors.orange.shade700),
          const SizedBox(width: 12),
          _buildStatCard("VIP Clients", "42", Colors.orange.shade600),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewClientListItem(Client client, Map<String, dynamic> data) {
    return InkWell(
      onTap: () => _showWhatsAppDialog(client),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primaryGold.withOpacity(0.8),
              child: Text(
                client.name[0],
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              radius: 25,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        client.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (client.isVip) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star,
                          color: AppTheme.primaryGold,
                          size: 18,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${data['event']} • ${data['orders']} orders',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: Colors.white54,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        data['date'],
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (data['isActive'])
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'ACTIVE',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Future<void> _launchWhatsApp(String phone) async {
    final String url = "https://wa.me/$phone?text=Hello from Aleendz Catering!";
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _showWhatsAppDialog(Client client) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardGrey,
          title: Text(
            'Contact ${client.name}',
            style: const TextStyle(color: Colors.white),
          ),
          content: Text(
            'Send a message to ${client.phoneNo} on WhatsApp?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white54),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text(
                'Open WhatsApp',
                style: TextStyle(color: AppTheme.primaryGold),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  await _launchWhatsApp(client.phoneNo);
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.redAccent,
                      content: Text(
                        'Could not open WhatsApp. Is it installed?',
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }
}
