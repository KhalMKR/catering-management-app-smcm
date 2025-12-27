import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/staff_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'add_edit_staff_page.dart';
import 'home_dashboard.dart';
import 'bookings_screen.dart';
import 'menu_catalog.dart';
import 'client_list.dart';
import '../widgets/navigation_bar.dart';

// Helper class to combine staff data for easier filtering
class StaffData {
  final Staff staff;
  final Map<String, dynamic> extraData;

  StaffData({required this.staff, required this.extraData});
}

class StaffList extends StatefulWidget {
  const StaffList({super.key});

  @override
  State<StaffList> createState() => _StaffListState();
}

class _StaffListState extends State<StaffList> {
  final List<StaffData> _fullStaffList = [];
  List<StaffData> _filteredStaffs = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All Staffs';
  final _databaseService = DatabaseService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterStaffs);
    _loadStaffs();
  }

  Future<void> _loadStaffs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final staffs = await _databaseService.getStaffs();
      _fullStaffList.clear();
      for (var staff in staffs) {
        _fullStaffList.add(
          StaffData(staff: staff, extraData: {'email': staff.email ?? 'N/A'}),
        );
      }
      if (mounted) {
        setState(() {
          _filteredStaffs = List.from(_fullStaffList);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading staffs: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _filterStaffs() {
    List<StaffData> results = List.from(_fullStaffList);
    final String query = _searchController.text.toLowerCase();

    if (query.isNotEmpty) {
      results = results.where((data) {
        return data.staff.name.toLowerCase().contains(query) ||
            data.staff.phoneNo.contains(query) ||
            (data.staff.email?.toLowerCase().contains(query) ?? false);
      }).toList();
    }
    if (mounted) {
      setState(() {
        _filteredStaffs = results;
      });
    }
  }

  void _updateFilter(String newFilter) {
    setState(() {
      _selectedFilter = newFilter;
    });
    _filterStaffs();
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
        title: const Text(
          'Staff',
          style: TextStyle(
            color: AppTheme.primaryGold,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryGold),
            onPressed: _loadStaffs,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            )
          : Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search staffs...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _filterStaffs();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: ['All Staffs', 'Active', 'Inactive']
                        .map(
                          (filter) => Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(filter),
                              selected: _selectedFilter == filter,
                              onSelected: (_) => _updateFilter(filter),
                              backgroundColor: Colors.grey[200],
                              selectedColor: AppTheme.primaryGold.withOpacity(
                                0.3,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Staff List
                Expanded(
                  child: _filteredStaffs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.group,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No staffs found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredStaffs.length,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemBuilder: (context, index) {
                            final staffData = _filteredStaffs[index];
                            final staff = staffData.staff;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12.0),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppTheme.primaryGold,
                                  child: Text(
                                    staff.name[0].toUpperCase(),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Text(
                                  staff.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(staff.phoneNo),
                                    if (staff.email != null)
                                      Text('Email: ${staff.email}'),
                                  ],
                                ),
                                trailing: PopupMenuButton(
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      child: const Text('Edit'),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                AddEditStaffPage(staff: staff),
                                          ),
                                        ).then((_) => _loadStaffs());
                                      },
                                    ),
                                    PopupMenuItem(
                                      child: const Text('Delete'),
                                      onTap: () {
                                        _showDeleteConfirmation(
                                          context,
                                          staff.id,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AddEditStaffPage(staff: staff),
                                    ),
                                  ).then((_) => _loadStaffs());
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditStaffPage()),
          ).then((_) => _loadStaffs());
        },
        backgroundColor: AppTheme.primaryGold,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: null,
    );
  }

  void _showDeleteConfirmation(BuildContext context, String staffId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff'),
        content: const Text(
          'Are you sure you want to delete this staff member?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _databaseService.deleteStaff(staffId);
                _loadStaffs();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Staff deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error deleting staff: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
