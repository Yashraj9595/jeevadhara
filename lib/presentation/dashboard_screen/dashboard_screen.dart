import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/bottom_navigation_widget.dart';
import './widgets/critical_alerts_preview.dart';
import './widgets/dashboard_header.dart';
import './widgets/national_water_level_card.dart';
import './widgets/quick_actions_grid.dart';
import './widgets/recent_station_updates.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  // Mock user data - replace with actual authentication
  String _userRole = 'Researcher';
  String _selectedLocation = 'Maharashtra, India';
  bool _isLoading = false;
  DateTime _lastUpdated = DateTime.now();

  // Mock data for dashboard components
  final Map<String, dynamic> _waterLevelData = {
    'currentLevel': 45.67,
    'previousLevel': 42.34,
    'activeStations': 1247,
    'criticalAlerts': 23,
    'lastUpdated': DateTime.now().subtract(const Duration(minutes: 5)),
  };

  final List<Map<String, dynamic>> _criticalAlerts = [
    {
      'id': 1,
      'title': 'Water Level Critical Drop',
      'location': 'Pune District, Maharashtra',
      'severity': 'high',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
    },
    {
      'id': 2,
      'title': 'Station Communication Lost',
      'location': 'Nashik District, Maharashtra',
      'severity': 'medium',
      'timestamp': DateTime.now().subtract(const Duration(hours: 4)),
    },
    {
      'id': 3,
      'title': 'Unusual Water Level Spike',
      'location': 'Mumbai Suburban, Maharashtra',
      'severity': 'medium',
      'timestamp': DateTime.now().subtract(const Duration(hours: 6)),
    },
    {
      'id': 4,
      'title': 'Sensor Calibration Required',
      'location': 'Aurangabad District, Maharashtra',
      'severity': 'low',
      'timestamp': DateTime.now().subtract(const Duration(hours: 8)),
    },
  ];

  final List<Map<String, dynamic>> _stationUpdates = [
    {
      'id': 'DWLR001',
      'name': 'Pune Central Station',
      'location': 'Pune, Maharashtra',
      'waterLevel': 67.8,
      'previousLevel': 65.2,
      'status': 'normal',
      'isOnline': true,
      'lastUpdate': DateTime.now().subtract(const Duration(minutes: 3)),
    },
    {
      'id': 'DWLR002',
      'name': 'Mumbai Coastal Station',
      'location': 'Mumbai, Maharashtra',
      'waterLevel': 34.5,
      'previousLevel': 38.9,
      'status': 'warning',
      'isOnline': true,
      'lastUpdate': DateTime.now().subtract(const Duration(minutes: 7)),
    },
    {
      'id': 'DWLR003',
      'name': 'Nashik Valley Station',
      'location': 'Nashik, Maharashtra',
      'waterLevel': 89.2,
      'previousLevel': 87.6,
      'status': 'normal',
      'isOnline': false,
      'lastUpdate': DateTime.now().subtract(const Duration(hours: 2)),
    },
    {
      'id': 'DWLR004',
      'name': 'Aurangabad Hills Station',
      'location': 'Aurangabad, Maharashtra',
      'waterLevel': 23.1,
      'previousLevel': 29.8,
      'status': 'critical',
      'isOnline': true,
      'lastUpdate': DateTime.now().subtract(const Duration(minutes: 12)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeDashboard();
  }

  Future<void> _initializeDashboard() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate data loading
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        _isLoading = false;
        _lastUpdated = DateTime.now();
      });
    }
  }

  Future<void> _refreshDashboard() async {
    HapticFeedback.lightImpact();

    setState(() {
      _isLoading = true;
    });

    // Simulate refresh with updated data
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
        _lastUpdated = DateTime.now();
        // Update water level data with slight variations
        _waterLevelData['currentLevel'] =
            (_waterLevelData['currentLevel'] as double) +
                (DateTime.now().millisecond % 10 - 5) * 0.1;
        _waterLevelData['lastUpdated'] = DateTime.now();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Column(
        children: [
          DashboardHeader(
            userRole: _userRole,
            selectedLocation: _selectedLocation,
            alertCount: _criticalAlerts.length,
            onLocationTap: _showLocationSelector,
            onNotificationTap: _navigateToAlerts,
          ),
          Expanded(
            child: RefreshIndicator(
              key: _refreshIndicatorKey,
              onRefresh: _refreshDashboard,
              color: AppTheme.lightTheme.primaryColor,
              backgroundColor: AppTheme.lightTheme.colorScheme.surface,
              child:
                  _isLoading ? _buildLoadingState() : _buildDashboardContent(),
            ),
          ),
          BottomNavigationWidget(
            currentIndex: 0,
            onTap: _handleBottomNavigation,
          ),
        ],
      ),
      floatingActionButton: _userRole.toLowerCase() == 'admin'
          ? _buildFloatingActionButton()
          : null,
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      children: [
        _buildShimmerCard(height: 25.h),
        _buildShimmerCard(height: 20.h),
        _buildShimmerCard(height: 20.h),
        _buildShimmerCard(height: 30.h),
      ],
    );
  }

  Widget _buildShimmerCard({required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.lightTheme.colorScheme.surface,
              AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
              AppTheme.lightTheme.colorScheme.surface,
            ],
            stops: const [0.0, 0.5, 1.0],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardContent() {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      children: [
        // National Water Level Summary Card
        NationalWaterLevelCard(
          waterLevelData: _waterLevelData,
          onTap: _navigateToAnalytics,
        ),

        // Critical Alerts Preview
        CriticalAlertsPreview(
          alerts: _criticalAlerts,
          onViewAll: _navigateToAlerts,
        ),

        // Recent Station Updates
        RecentStationUpdates(
          stationUpdates: _stationUpdates,
          onStationTap: _navigateToStationDetail,
        ),

        // Quick Actions Grid
        QuickActionsGrid(
          userRole: _userRole,
          onActionTap: _handleQuickAction,
        ),

        // Last updated info
        Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: 'sync',
                color: AppTheme.lightTheme.primaryColor,
                size: 16,
              ),
              SizedBox(width: 2.w),
              Text(
                'Last updated: ${_formatLastUpdated(_lastUpdated)}',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 2.h),
      ],
    );
  }

  Widget? _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: _showAddStationDialog,
      backgroundColor:
          AppTheme.lightTheme.floatingActionButtonTheme.backgroundColor,
      foregroundColor:
          AppTheme.lightTheme.floatingActionButtonTheme.foregroundColor,
      icon: CustomIconWidget(
        iconName: 'add_location',
        color: AppTheme.onSecondaryLight,
        size: 20,
      ),
      label: Text(
        'Add Station',
        style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
          color: AppTheme.onSecondaryLight,
        ),
      ),
    );
  }

  void _showLocationSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Select Monitoring Region',
              style: AppTheme.lightTheme.textTheme.titleLarge,
            ),
            SizedBox(height: 2.h),
            ...[
              'Maharashtra, India',
              'Karnataka, India',
              'Gujarat, India',
              'Rajasthan, India',
              'All India',
            ]
                .map((location) => ListTile(
                      title: Text(location),
                      trailing: _selectedLocation == location
                          ? CustomIconWidget(
                              iconName: 'check',
                              color: AppTheme.lightTheme.primaryColor,
                              size: 20,
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedLocation = location;
                        });
                        Navigator.pop(context);
                      },
                    ))
                .toList(),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showAddStationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add New DWLR Station'),
        content: Text(
            'This feature allows administrators to add new Data Water Level Recorder stations to the monitoring network.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to add station screen
            },
            child: Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _navigateToAlerts() {
    Navigator.pushNamed(context, '/alerts-management-screen');
  }

  void _navigateToAnalytics() {
    Navigator.pushNamed(context, '/analytics-dashboard-screen');
  }

  void _navigateToStationDetail(Map<String, dynamic> station) {
    Navigator.pushNamed(
      context,
      '/station-detail-screen',
      arguments: station,
    );
  }

  void _handleQuickAction(String actionKey) {
    switch (actionKey) {
      case 'view_map':
        Navigator.pushNamed(context, '/interactive-map-screen');
        break;
      case 'view_alerts':
        Navigator.pushNamed(context, '/alerts-management-screen');
        break;
      case 'analytics':
        Navigator.pushNamed(context, '/analytics-dashboard-screen');
        break;
      case 'add_station':
        _showAddStationDialog();
        break;
      default:
        _showFeatureComingSoon(actionKey);
    }
  }

  void _showFeatureComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!'),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleBottomNavigation(int index) {
    final routes = [
      '/dashboard-screen',
      '/interactive-map-screen',
      '/alerts-management-screen',
      '/analytics-dashboard-screen',
      '/profile-screen',
    ];

    if (index != 0 && index < routes.length) {
      Navigator.pushNamed(context, routes[index]);
    }
  }

  String _formatLastUpdated(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
