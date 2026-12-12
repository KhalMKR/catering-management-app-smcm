import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/client_model.dart';
import '../services/database_service.dart';
import '../services/contact_sync_service.dart';
import 'add_edit_client_page.dart';
import 'order_history_page.dart';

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
  final List<ClientData> _fullClientList = [];
  List<ClientData> _filteredClients = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All Clients';
  final _databaseService = DatabaseService();
  final _contactSyncService = ContactSyncService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterClients);
    _loadClients();
  }

  Future<void> _loadClients() async {
    setState(() => _isLoading = true);
    try {
      final clients = await _databaseService.getClients();
      _fullClientList.clear();

      for (var client in clients) {
        final bookings = await _databaseService.getBookingsByClient(client.id);
        final orderCount = bookings.length;
        String lastDate = 'N/A';
        if (bookings.isNotEmpty) {
          lastDate = bookings.first.eventDate;
        }

        _fullClientList.add(
          ClientData(
            client: client,
            extraData: {
              'event': 'Event Type',
              'orders': orderCount,
              'date': lastDate,
              'isActive': bookings.isNotEmpty,
            },
          ),
        );
      }
      if (mounted) {
        setState(() {
          _filteredClients = List.from(_fullClientList);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _filterClients() {
    List<ClientData> results = List.from(_fullClientList);
    final String query = _searchController.text.toLowerCase();

    if (_selectedFilter == 'VIP') {
      results = results.where((data) => data.client.isVip).toList();
    } else if (_selectedFilter == 'Recent') {
      results = results.where((data) => data.extraData['isActive']).toList();
    } else if (_selectedFilter == 'Allergies') {
      // SIMULATED CR-03 — filters clients with recorded allergens
      results = results.where((data) {
        final allergens = data.client.allergens;
        return allergens != null && allergens.trim().isNotEmpty;
      }).toList();
    }

    if (query.isNotEmpty) {
      // SIMULATED CR-03 — extends search matching to client allergens
      results = results.where((data) {
        final nameMatch = data.client.name.toLowerCase().contains(query);
        final allergenMatch =
            data.client.allergens?.toLowerCase().contains(query) ?? false;
        return nameMatch || allergenMatch;
      }).toList();
    }
    if (mounted) setState(() => _filteredClients = results);
  }

  void _updateFilter(String newFilter) {
    if (mounted) setState(() => _selectedFilter = newFilter);
    _filterClients();
  }

  void _navigateToAddClientPage() async {
    final newClient = await Navigator.of(context).push<Client>(
      MaterialPageRoute(builder: (context) => const AddEditClientPage()),
    );
    if (newClient != null && mounted) {
      _loadClients();
    }
  }

  void _navigateToOrderHistory(Client client) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => OrderHistoryPage(client: client)),
    );
  }

  Future<void> _syncAllClientsToContacts() async {
    try {
      final hasPermission = await _contactSyncService.hasContactPermission();
      if (!hasPermission && mounted) {
        final granted = await _contactSyncService.requestContactPermission();
        if (!granted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Contact permission required to sync'),
              ),
            );
          }
          return;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Syncing clients to contacts...')),
        );
      }

      final clients = _fullClientList.map((c) => c.client).toList();
      final results = await _contactSyncService.syncClientsToContacts(clients);

      if (mounted) {
        final successful = results.values.where((r) => r).length;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Synced $successful client(s) to contacts'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Sync failed: ${e.toString()}')));
      }
    }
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
        actions: [
          IconButton(
            icon: const Icon(Icons.contacts, color: AppTheme.primaryGold),
            onPressed: _syncAllClientsToContacts,
            tooltip: 'Sync to contacts',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryGold),
            onPressed: _loadClients,
          ),
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryGold),
            onPressed: _navigateToAddClientPage,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            )
          : Column(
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
                            color: Colors.grey.withOpacity(0.2),
                            height: 1,
                            indent: 80,
                            endIndent: 16,
                          ),
                          itemBuilder: (context, index) {
                            return _buildNewClientListItem(
                              _filteredClients[index].client,
                              _filteredClients[index].extraData,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildNewClientListItem(Client client, Map<String, dynamic> data) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return InkWell(
      onTap: () => _navigateToOrderHistory(client),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primaryGold.withOpacity(0.8),
              radius: 25,
              child: Text(
                client.name.isNotEmpty ? client.name[0] : '?',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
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
                        style: TextStyle(
                          color: textColor,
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
                    style: TextStyle(color: subTextColor, fontSize: 13),
                  ),
                  if (client.allergens != null &&
                      client.allergens!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '⚠️ Allergies: ${client.allergens!}',
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: subTextColor, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        data['date'],
                        style: TextStyle(color: subTextColor, fontSize: 12),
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
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: subTextColor),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No clients found.',
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium?.color,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final hintColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        style: TextStyle(color: textColor),
        decoration: InputDecoration(
          hintText: 'Search clients...',
          hintStyle: TextStyle(color: hintColor),
          prefixIcon: Icon(Icons.search, color: hintColor),
          filled: true,
          fillColor: cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    // SIMULATED CR-03 — replaces unhandled Favorites chip with Allergies
    final filters = ['All Clients', 'VIP', 'Recent', 'Allergies'];
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: filters.map((label) {
          final bool isSelected = _selectedFilter == label;
          return ActionChip(
            label: Text(label),
            labelStyle: TextStyle(color: isSelected ? Colors.black : textColor),
            backgroundColor: isSelected ? AppTheme.primaryGold : cardColor,
            onPressed: () => _updateFilter(label),
            side: BorderSide.none,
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
          _buildStatCard(
            "Total Clients",
            "${_fullClientList.length}",
            Colors.orange.shade800,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            "Active",
            "${_fullClientList.where((c) => c.extraData['isActive']).length}",
            Colors.orange.shade700,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            "VIP",
            "${_fullClientList.where((c) => c.client.isVip).length}",
            Colors.orange.shade600,
          ),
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
                color: Colors.white70,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
