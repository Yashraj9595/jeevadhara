import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/alert_acknowledgment_dialog.dart';
import './widgets/alert_card_widget.dart';
import './widgets/alert_filter_bottom_sheet.dart';
import './widgets/create_alert_dialog.dart';

class AlertsManagementScreen extends StatefulWidget {
  const AlertsManagementScreen({Key? key}) : super(key: key);

  @override
  State<AlertsManagementScreen> createState() => _AlertsManagementScreenState();
}

class _AlertsManagementScreenState extends State<AlertsManagementScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentBottomIndex = 2; // Alerts tab active
  String _currentUserRole = 'Admin'; // Mock user role
  Map<String, dynamic> _currentFilters = {};
  bool _isLoading = false;
  bool _isRefreshing = false;

  // Mock alerts data
  List<Map<String, dynamic>> _allAlerts = [
    {
      'id': 1,
      'stationName': 'Yamuna Monitoring Station',
      'stationId': 'YMS-001',
      'severity': 'Critical',
      'alertType': 'Critical Depletion',
      'region': 'North India',
      'waterLevel': 2.1,
      'threshold': 5.0,
      'latitude': 28.6139,
      'longitude': 77.2090,
      'description':
          'Water level has dropped below critical threshold. Immediate action required.',
      'status': 'Active',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      'deviation': 2.9,
      'expanded': false,
      'assignedTo': null,
      'notes': null,
    },
    {
      'id': 2,
      'stationName': 'Ganga Basin Monitor',
      'stationId': 'GBM-045',
      'severity': 'High',
      'alertType': 'Water Level Drop',
      'region': 'East India',
      'waterLevel': 4.2,
      'threshold': 6.5,
      'latitude': 25.3176,
      'longitude': 82.9739,
      'description':
          'Significant water level decline observed over the past 48 hours.',
      'status': 'Acknowledged',
      'timestamp': DateTime.now().subtract(const Duration(hours: 6)),
      'deviation': 2.3,
      'expanded': false,
      'assignedTo': 'Dr. Rajesh Kumar',
      'notes': 'Field team dispatched for investigation.',
    },
    {
      'id': 3,
      'stationName': 'Krishna River Station',
      'stationId': 'KRS-023',
      'severity': 'Medium',
      'alertType': 'Rapid Decline',
      'region': 'South India',
      'waterLevel': 7.8,
      'threshold': 9.0,
      'latitude': 16.5062,
      'longitude': 80.6480,
      'description': 'Moderate decline in groundwater levels detected.',
      'status': 'Resolved',
      'timestamp': DateTime.now().subtract(const Duration(days: 1)),
      'deviation': 1.2,
      'expanded': false,
      'assignedTo': 'Ms. Priya Sharma',
      'notes': 'Issue resolved after monsoon recharge.',
    },
    {
      'id': 4,
      'stationName': 'Narmada Valley Point',
      'stationId': 'NVP-067',
      'severity': 'High',
      'alertType': 'Threshold Breach',
      'region': 'Central India',
      'waterLevel': 3.5,
      'threshold': 5.5,
      'latitude': 22.7196,
      'longitude': 75.8577,
      'description': 'Water level has breached the minimum threshold limit.',
      'status': 'Active',
      'timestamp': DateTime.now().subtract(const Duration(hours: 4)),
      'deviation': 2.0,
      'expanded': false,
      'assignedTo': null,
      'notes': null,
    },
    {
      'id': 5,
      'stationName': 'Indus Basin Monitor',
      'stationId': 'IBM-089',
      'severity': 'Low',
      'alertType': 'System Malfunction',
      'region': 'West India',
      'waterLevel': 8.9,
      'threshold': 8.0,
      'latitude': 24.5854,
      'longitude': 73.7125,
      'description': 'Sensor calibration required for accurate readings.',
      'status': 'Acknowledged',
      'timestamp': DateTime.now().subtract(const Duration(hours: 8)),
      'deviation': 0.9,
      'expanded': false,
      'assignedTo': 'Mr. Amit Patel',
      'notes': 'Maintenance team scheduled for tomorrow.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAlerts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: _buildTabBarView(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton:
          _currentUserRole == 'Admin' ? _buildFloatingActionButton() : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: AppTheme.elevationShadow(1, isLight: true),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alerts Management',
                  style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  'Monitor and manage groundwater alerts',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _buildAlertCountBadges(),
          SizedBox(width: 3.w),
          GestureDetector(
            onTap: _showFilterBottomSheet,
            child: Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: 'filter_list',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCountBadges() {
    final activeCount = _getFilteredAlerts('Active').length;
    final acknowledgedCount = _getFilteredAlerts('Acknowledged').length;
    final resolvedCount = _getFilteredAlerts('Resolved').length;

    return Row(
      children: [
        _buildCountBadge(
            'Active', activeCount, AppTheme.lightTheme.colorScheme.error),
        SizedBox(width: 2.w),
        _buildCountBadge('Ack', acknowledgedCount, const Color(0xFFFF9800)),
        SizedBox(width: 2.w),
        _buildCountBadge('Resolved', resolvedCount,
            AppTheme.lightTheme.colorScheme.tertiary),
      ],
    );
  }

  Widget _buildCountBadge(String label, int count, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontSize: 8.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppTheme.lightTheme.colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(text: 'Active'),
          Tab(text: 'Acknowledged'),
          Tab(text: 'Resolved'),
        ],
      ),
    );
  }

  Widget _buildTabBarView() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildAlertsList('Active'),
        _buildAlertsList('Acknowledged'),
        _buildAlertsList('Resolved'),
      ],
    );
  }

  Widget _buildAlertsList(String status) {
    final alerts = _getFilteredAlerts(status);

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (alerts.isEmpty) {
      return _buildEmptyState(status);
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 2.h),
        itemCount: alerts.length,
        itemBuilder: (context, index) {
          final alert = alerts[index];
          return AlertCardWidget(
            alert: alert,
            userRole: _currentUserRole,
            onTap: () => _navigateToStationDetail(alert),
            onAcknowledge: () =>
                _showAcknowledgmentDialog(alert, 'acknowledge'),
            onResolve: () => _showAcknowledgmentDialog(alert, 'resolve'),
            onDelete: () => _showDeleteConfirmation(alert),
            onAssign: () => _showAssignDialog(alert),
            onAddNotes: () => _showNotesDialog(alert),
            onExport: () => _exportAlert(alert),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String status) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: status == 'Active'
                ? 'notifications_off'
                : status == 'Acknowledged'
                    ? 'check_circle_outline'
                    : 'done_all',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 64,
          ),
          SizedBox(height: 2.h),
          Text(
            'No ${status.toLowerCase()} alerts',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            status == 'Active'
                ? 'All systems are running normally'
                : status == 'Acknowledged'
                    ? 'No alerts awaiting acknowledgment'
                    : 'No resolved alerts to display',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentBottomIndex,
      type: BottomNavigationBarType.fixed,
      onTap: _onBottomNavTap,
      items: [
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'dashboard',
            color: _currentBottomIndex == 0
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'map',
            color: _currentBottomIndex == 1
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'Map',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'notifications',
            color: _currentBottomIndex == 2
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'Alerts',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'analytics',
            color: _currentBottomIndex == 3
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'Analytics',
        ),
      ],
    );
  }

  Widget? _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _showCreateAlertDialog,
      child: CustomIconWidget(
        iconName: 'add',
        color: AppTheme.lightTheme.colorScheme.onSecondary,
        size: 24,
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredAlerts(String status) {
    var filteredAlerts =
        _allAlerts.where((alert) => alert['status'] == status).toList();

    // Apply additional filters
    if (_currentFilters['severity'] != null) {
      filteredAlerts = filteredAlerts
          .where((alert) => alert['severity'] == _currentFilters['severity'])
          .toList();
    }

    if (_currentFilters['region'] != null) {
      filteredAlerts = filteredAlerts
          .where((alert) => alert['region'] == _currentFilters['region'])
          .toList();
    }

    if (_currentFilters['dateRange'] != null) {
      final dateRange = _currentFilters['dateRange'] as DateTimeRange;
      filteredAlerts = filteredAlerts.where((alert) {
        final alertDate = alert['timestamp'] as DateTime;
        return alertDate.isAfter(dateRange.start) &&
            alertDate.isBefore(dateRange.end);
      }).toList();
    }

    // Sort by timestamp (newest first)
    filteredAlerts.sort((a, b) =>
        (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime));

    return filteredAlerts;
  }

  void _loadAlerts() {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Provide haptic feedback
    HapticFeedback.mediumImpact();

    // Simulate API refresh
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AlertFilterBottomSheet(
        currentFilters: _currentFilters,
        onFiltersApplied: (filters) {
          setState(() {
            _currentFilters = filters;
          });
        },
      ),
    );
  }

  void _showAcknowledgmentDialog(Map<String, dynamic> alert, String action) {
    showDialog(
      context: context,
      builder: (context) => AlertAcknowledgmentDialog(
        alert: alert,
        action: action,
        onConfirm: (comment, estimatedTime) {
          _handleAlertAction(alert, action, comment, estimatedTime);
        },
      ),
    );
  }

  void _showCreateAlertDialog() {
    showDialog(
      context: context,
      builder: (context) => CreateAlertDialog(
        onCreateAlert: (alertData) {
          setState(() {
            _allAlerts.insert(0, alertData);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Alert created successfully'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Alert'),
        content: Text(
            'Are you sure you want to delete the alert for ${alert['stationName']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _allAlerts.removeWhere((a) => a['id'] == alert['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Alert deleted successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAssignDialog(Map<String, dynamic> alert) {
    final TextEditingController assignController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Alert'),
        content: TextField(
          controller: assignController,
          decoration: const InputDecoration(
            labelText: 'Assign to',
            hintText: 'Enter user name or email',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (assignController.text.trim().isNotEmpty) {
                setState(() {
                  final index =
                      _allAlerts.indexWhere((a) => a['id'] == alert['id']);
                  if (index != -1) {
                    _allAlerts[index]['assignedTo'] =
                        assignController.text.trim();
                  }
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Alert assigned successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }

  void _showNotesDialog(Map<String, dynamic> alert) {
    final TextEditingController notesController = TextEditingController();
    notesController.text = alert['notes'] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Notes'),
        content: TextField(
          controller: notesController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Notes',
            hintText: 'Enter additional notes...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final index =
                    _allAlerts.indexWhere((a) => a['id'] == alert['id']);
                if (index != -1) {
                  _allAlerts[index]['notes'] = notesController.text.trim();
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notes updated successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _handleAlertAction(Map<String, dynamic> alert, String action,
      String comment, String? estimatedTime) {
    setState(() {
      final index = _allAlerts.indexWhere((a) => a['id'] == alert['id']);
      if (index != -1) {
        if (action == 'acknowledge') {
          _allAlerts[index]['status'] = 'Acknowledged';
        } else if (action == 'resolve') {
          _allAlerts[index]['status'] = 'Resolved';
        }
        _allAlerts[index]['notes'] = comment;
        if (estimatedTime != null) {
          _allAlerts[index]['estimatedResolution'] = estimatedTime;
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert ${action}d successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _exportAlert(Map<String, dynamic> alert) {
    // Simulate export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Alert exported successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _navigateToStationDetail(Map<String, dynamic> alert) {
    Navigator.pushNamed(
      context,
      '/station-detail-screen',
      arguments: {
        'stationId': alert['stationId'],
        'alertContext': true,
      },
    );
  }

  void _onBottomNavTap(int index) {
    if (index == _currentBottomIndex) return;

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard-screen');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/interactive-map-screen');
        break;
      case 2:
        // Current screen - do nothing
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/analytics-dashboard-screen');
        break;
    }
  }
}
