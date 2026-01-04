import 'package:catering_management_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import '../widgets/stats_card.dart';
import '../services/notify_service.dart';
import '../services/supabase_service.dart';
import 'booking_wizard.dart';
import 'chatbot_screen.dart';
import '../theme/app_theme.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final NotifyService _notifyService = NotifyService();
  bool _loading = true;
  double _thisMonthRevenue = 0.0;
  int _next7DaysCount = 0;
  int _pendingInvoices = 0;
  List<Map<String, dynamic>> _todaySchedule = [];

  @override
  void initState() {
    super.initState();
    _notifyService.addListener(_onNotifyChanged);
    _loadDashboardData();
  }

  void _onNotifyChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifyService.removeListener(_onNotifyChanged);
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await authService.value.logOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Logout failed')));
    }
  }

  Future<void> _loadDashboardData() async {
    setState(() => _loading = true);

    try {
      final userId = authService.value.currentUser?.uid;
      if (userId == null) return;

      final client = SupabaseService.client;
      final bookingsResp = await client
          .from('bookings')
          .select()
          .eq('created_by_uid', userId)
          .order('event_date', ascending: true);

      final bookings = (bookingsResp as List).cast<Map<String, dynamic>>();

      double parseAmount(Map<String, dynamic> b) {
        final keys = [
          'total_price',
          'total_amount',
          'amount',
          'total',
          'price',
        ];
        for (final k in keys) {
          if (b.containsKey(k) && b[k] != null) {
            final v = b[k];
            if (v is num) return v.toDouble();
            if (v is String) return double.tryParse(v) ?? 0.0;
          }
        }
        print("❌ DEBUG: No amount found in booking: ${b.keys.toList()}");
        return 0.0;
      }

      final now = DateTime.now();
      final firstOfMonth = DateTime(now.year, now.month, 1);
      final sevenDays = now.add(const Duration(days: 7));

      double revenue = 0.0;
      int upcoming = 0;
      int pending = 0;
      final todayList = <Map<String, dynamic>>[];

      for (final b in bookings) {
        DateTime? eventDate;
        if (b['event_date'] != null) {
          final ed = b['event_date'];
          if (ed is String) {
            try {
              eventDate = DateTime.parse(ed);
            } catch (_) {
              eventDate = null;
            }
          } else if (ed is DateTime) {
            eventDate = ed;
          }
        }

        if (eventDate != null &&
            !eventDate.isBefore(firstOfMonth) &&
            eventDate.month == now.month) {
          revenue += parseAmount(b);
        }

        if (eventDate != null &&
            !eventDate.isBefore(now) &&
            !eventDate.isAfter(sevenDays)) {
          upcoming += 1;
        }

        final invoiceStatus = (b['invoice_status'] ?? b['status'] ?? '')
            .toString()
            .toLowerCase();
        if (invoiceStatus.contains('pending') ||
            invoiceStatus.contains('unpaid') ||
            invoiceStatus.contains('due')) {
          pending += 1;
        }

        if (eventDate != null &&
            eventDate.year == now.year &&
            eventDate.month == now.month &&
            eventDate.day == now.day) {
          todayList.add(b);
        }
      }

      setState(() {
        _thisMonthRevenue = revenue;
        _next7DaysCount = upcoming;
        _pendingInvoices = pending;
        _todaySchedule = todayList;
      });
    } catch (e) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final appBarBg = Theme.of(context).appBarTheme.backgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: appBarBg,
        title: Builder(
          builder: (context) {
            final userId = authService.value.currentUser?.uid;
            if (userId == null) {
              return const Text(
                'Hi, User',
                style: TextStyle(
                  color: AppTheme.primaryGold,
                  fontWeight: FontWeight.w700,
                ),
              );
            }
            return FutureBuilder(
              future: authService.value.getUserProfile(userId),
              builder: (context, snapshot) {
                String displayName = 'User';
                if (snapshot.hasData && snapshot.data != null) {
                  displayName = snapshot.data!.fullName;
                }
                return Text(
                  'Hi, $displayName',
                  style: const TextStyle(
                    color: AppTheme.primaryGold,
                    fontWeight: FontWeight.w700,
                  ),
                );
              },
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.psychology, color: AppTheme.primaryGold),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatbotScreen()),
            ),
            tooltip: 'AI Assistant',
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications,
                  color: AppTheme.primaryGold,
                ),
                onPressed: () => _notifyService.markAllRead(),
                tooltip: 'Notifications',
              ),
              if (_notifyService.unreadCount > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.all(4.0),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        '${_notifyService.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.primaryGold),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatsCard(
                    label: 'This Month',
                    value: _loading
                        ? 'Loading...'
                        : 'RM ${_thisMonthRevenue.toStringAsFixed(0)}',
                    icon: Icons.attach_money,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsCard(
                    label: 'Next 7 Days',
                    value: _loading ? '...' : '$_next7DaysCount',
                    icon: Icons.event,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsCard(
                    label: 'Pending Invoices',
                    value: _loading ? '...' : '$_pendingInvoices',
                    icon: Icons.receipt_long,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Card(
              color: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Today's Schedule",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _loading
                                  ? ''
                                  : (_todaySchedule.isEmpty
                                        ? 'No events today'
                                        : '${_todaySchedule.length} events scheduled'),
                              style: TextStyle(color: subTextColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 320,
                      child: _loading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.primaryGold,
                              ),
                            )
                          : _todaySchedule.isEmpty
                          ? Center(
                              child: Text(
                                'No events today',
                                style: TextStyle(color: subTextColor),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _todaySchedule.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final b = _todaySchedule[index];
                                final title =
                                    b['title'] ??
                                    b['name'] ??
                                    b['event_name'] ??
                                    'Event';
                                final statusRaw =
                                    (b['status'] ??
                                            b['invoice_status'] ??
                                            'Scheduled')
                                        .toString();
                                final status = statusRaw.isNotEmpty
                                    ? statusRaw[0].toUpperCase() +
                                          statusRaw.substring(1)
                                    : 'Scheduled';
                                final time = _formatTimeFromBooking(b);
                                final statusColor = _colorForStatus(statusRaw);
                                return _buildScheduleTile(
                                  title,
                                  time,
                                  status,
                                  statusColor,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const BookingWizardPage()),
        ),
        backgroundColor: AppTheme.primaryGold,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildScheduleTile(
    String title,
    String time,
    String status,
    Color statusColor,
  ) {
    final tileColor = Theme.of(context).canvasColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 2,
                height: 48,
                color: Colors.grey.withOpacity(0.2),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(time, style: TextStyle(color: subTextColor)),
                    Chip(
                      label: Text(
                        status,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                      backgroundColor: statusColor,
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeFromBooking(Map<String, dynamic> b) {
    final candidates = ['event_time', 'start_time', 'time', 'event_date'];
    for (final k in candidates) {
      if (b.containsKey(k) && b[k] != null) {
        final v = b[k];
        if (v is String) {
          try {
            final dt = DateTime.parse(v);
            return '${_twoDigits(dt.hour % 12 == 0 ? 12 : dt.hour % 12)}:${_twoDigits(dt.minute)} ${dt.hour >= 12 ? 'PM' : 'AM'}';
          } catch (_) {
            return v;
          }
        } else if (v is DateTime) {
          final dt = v;
          return '${_twoDigits(dt.hour % 12 == 0 ? 12 : dt.hour % 12)}:${_twoDigits(dt.minute)} ${dt.hour >= 12 ? 'PM' : 'AM'}';
        }
      }
    }
    return '';
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  Color _colorForStatus(String raw) {
    final s = raw.toLowerCase();
    if (s.contains('completed')) return Colors.green;
    if (s.contains('delivery') || s.contains('out')) return Colors.orange;
    if (s.contains('prep')) return Colors.blue;
    if (s.contains('pending') || s.contains('scheduled')) return Colors.grey;
    return Colors.grey;
  }
}
