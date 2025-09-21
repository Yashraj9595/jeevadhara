import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class QuickActionsGrid extends StatelessWidget {
  final String userRole;
  final Function(String)? onActionTap;

  const QuickActionsGrid({
    Key? key,
    required this.userRole,
    this.onActionTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final actions = _getActionsForRole(userRole);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Text(
              'Quick Actions',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 1.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 3.w,
              mainAxisSpacing: 2.h,
              childAspectRatio: 1.5,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              return _buildActionCard(actions[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(Map<String, dynamic> action) {
    final isEnabled = action['enabled'] as bool? ?? true;

    return GestureDetector(
      onTap:
          isEnabled ? () => onActionTap?.call(action['key'] as String) : null,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isEnabled
              ? AppTheme.lightTheme.colorScheme.surface
              : AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          boxShadow:
              isEnabled ? AppTheme.elevationShadow(1, isLight: true) : null,
          border: Border.all(
            color: isEnabled
                ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
                : AppTheme.lightTheme.dividerColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: isEnabled
                    ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: CustomIconWidget(
                iconName: action['icon'] as String,
                color: isEnabled
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.3),
                size: 24,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              action['title'] as String,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: isEnabled
                    ? AppTheme.lightTheme.colorScheme.onSurface
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (action['subtitle'] != null) ...[
              SizedBox(height: 0.5.h),
              Text(
                action['subtitle'] as String,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: isEnabled
                      ? AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7)
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.3),
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getActionsForRole(String role) {
    final commonActions = [
      {
        'key': 'view_map',
        'title': 'Interactive Map',
        'subtitle': 'View stations',
        'icon': 'map',
        'enabled': true,
      },
      {
        'key': 'view_alerts',
        'title': 'Alerts',
        'subtitle': 'Manage alerts',
        'icon': 'notifications',
        'enabled': true,
      },
    ];

    switch (role.toLowerCase()) {
      case 'admin':
        return [
          ...commonActions,
          {
            'key': 'add_station',
            'title': 'Add Station',
            'subtitle': 'New DWLR',
            'icon': 'add_location',
            'enabled': true,
          },
          {
            'key': 'manage_users',
            'title': 'Manage Users',
            'subtitle': 'User roles',
            'icon': 'people',
            'enabled': true,
          },
          {
            'key': 'system_health',
            'title': 'System Health',
            'subtitle': 'Monitor APIs',
            'icon': 'health_and_safety',
            'enabled': true,
          },
          {
            'key': 'export_data',
            'title': 'Export Data',
            'subtitle': 'Download reports',
            'icon': 'download',
            'enabled': true,
          },
        ];

      case 'researcher':
        return [
          ...commonActions,
          {
            'key': 'analytics',
            'title': 'Analytics',
            'subtitle': 'Data insights',
            'icon': 'analytics',
            'enabled': true,
          },
          {
            'key': 'export_data',
            'title': 'Export Data',
            'subtitle': 'Download CSV',
            'icon': 'download',
            'enabled': true,
          },
          {
            'key': 'correlations',
            'title': 'Correlations',
            'subtitle': 'Rainfall vs GW',
            'icon': 'scatter_plot',
            'enabled': true,
          },
          {
            'key': 'trends',
            'title': 'Trend Analysis',
            'subtitle': 'Historical data',
            'icon': 'trending_up',
            'enabled': true,
          },
        ];

      case 'policymaker':
        return [
          ...commonActions,
          {
            'key': 'summary_reports',
            'title': 'Summary Reports',
            'subtitle': 'Executive view',
            'icon': 'assessment',
            'enabled': true,
          },
          {
            'key': 'regional_status',
            'title': 'Regional Status',
            'subtitle': 'State overview',
            'icon': 'location_city',
            'enabled': true,
          },
          {
            'key': 'forecasting',
            'title': 'Water Forecasts',
            'subtitle': 'Predictions',
            'icon': 'timeline',
            'enabled': true,
          },
          {
            'key': 'policy_insights',
            'title': 'Policy Insights',
            'subtitle': 'Recommendations',
            'icon': 'lightbulb',
            'enabled': true,
          },
        ];

      case 'field_officer':
        return [
          ...commonActions,
          {
            'key': 'nearby_stations',
            'title': 'Nearby Stations',
            'subtitle': 'Field locations',
            'icon': 'my_location',
            'enabled': true,
          },
          {
            'key': 'field_reports',
            'title': 'Field Reports',
            'subtitle': 'Submit data',
            'icon': 'assignment',
            'enabled': true,
          },
          {
            'key': 'maintenance',
            'title': 'Maintenance',
            'subtitle': 'Station status',
            'icon': 'build',
            'enabled': true,
          },
          {
            'key': 'emergency_alert',
            'title': 'Emergency Alert',
            'subtitle': 'Report issues',
            'icon': 'emergency',
            'enabled': true,
          },
        ];

      default:
        return [
          ...commonActions,
          {
            'key': 'view_data',
            'title': 'View Data',
            'subtitle': 'Station info',
            'icon': 'visibility',
            'enabled': true,
          },
          {
            'key': 'help',
            'title': 'Help & Support',
            'subtitle': 'Get assistance',
            'icon': 'help',
            'enabled': true,
          },
        ];
    }
  }
}
