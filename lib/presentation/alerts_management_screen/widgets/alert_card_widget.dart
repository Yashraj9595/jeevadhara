import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AlertCardWidget extends StatelessWidget {
  final Map<String, dynamic> alert;
  final String userRole;
  final VoidCallback? onTap;
  final VoidCallback? onAcknowledge;
  final VoidCallback? onResolve;
  final VoidCallback? onDelete;
  final VoidCallback? onAssign;
  final VoidCallback? onAddNotes;
  final VoidCallback? onExport;

  const AlertCardWidget({
    Key? key,
    required this.alert,
    required this.userRole,
    this.onTap,
    this.onAcknowledge,
    this.onResolve,
    this.onDelete,
    this.onAssign,
    this.onAddNotes,
    this.onExport,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String severity = alert['severity'] as String;
    final String status = alert['status'] as String;
    final DateTime timestamp = alert['timestamp'] as DateTime;
    final String stationName = alert['stationName'] as String;
    final String alertType = alert['alertType'] as String;
    final String region = alert['region'] as String;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Slidable(
        key: ValueKey(alert['id']),
        startActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: _buildStartActions(),
        ),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: _buildEndActions(),
        ),
        child: GestureDetector(
          onTap: onTap,
          onLongPress: () => _showContextMenu(context),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getSeverityColor(severity),
                width: 2,
              ),
              boxShadow: AppTheme.elevationShadow(1, isLight: true),
            ),
            child: Column(
              children: [
                _buildAlertHeader(),
                _buildAlertContent(),
                if (alert['expanded'] == true) _buildExpandedDetails(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<SlidableAction> _buildStartActions() {
    List<SlidableAction> actions = [];

    if (userRole == 'Field Officer' || userRole == 'Admin') {
      if (alert['status'] == 'Active') {
        actions.add(
          SlidableAction(
            onPressed: (context) => onAcknowledge?.call(),
            backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
            foregroundColor: AppTheme.lightTheme.colorScheme.onSecondary,
            icon: Icons.check_circle,
            label: 'Acknowledge',
          ),
        );
      }
    }

    if (userRole == 'Policymaker' || userRole == 'Admin') {
      if (alert['status'] == 'Acknowledged') {
        actions.add(
          SlidableAction(
            onPressed: (context) => onResolve?.call(),
            backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
            foregroundColor: AppTheme.lightTheme.colorScheme.onTertiary,
            icon: Icons.done_all,
            label: 'Resolve',
          ),
        );
      }
    }

    return actions;
  }

  List<SlidableAction> _buildEndActions() {
    List<SlidableAction> actions = [];

    if (userRole == 'Admin') {
      actions.add(
        SlidableAction(
          onPressed: (context) => onDelete?.call(),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          foregroundColor: AppTheme.lightTheme.colorScheme.onError,
          icon: Icons.delete,
          label: 'Delete',
        ),
      );
    }

    return actions;
  }

  Widget _buildAlertHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: _getSeverityColor(alert['severity'] as String)
            .withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 4.w,
            decoration: BoxDecoration(
              color: _getSeverityColor(alert['severity'] as String),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert['stationName'] as String,
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  alert['alertType'] as String,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(alert['status'] as String),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  alert['status'] as String,
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                _formatTimestamp(alert['timestamp'] as DateTime),
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlertContent() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'location_on',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 16,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  alert['region'] as String,
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            alert['description'] as String,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Water Level: ${alert['waterLevel']} m',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Toggle expanded state would be handled by parent
                },
                child: Row(
                  children: [
                    Text(
                      'Details',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    CustomIconWidget(
                      iconName: alert['expanded'] == true
                          ? 'expand_less'
                          : 'expand_more',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedDetails() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Station ID', alert['stationId'] as String),
          _buildDetailRow(
              'Coordinates', '${alert['latitude']}, ${alert['longitude']}'),
          _buildDetailRow('Threshold', '${alert['threshold']} m'),
          _buildDetailRow('Current Level', '${alert['waterLevel']} m'),
          _buildDetailRow('Deviation', '${alert['deviation']} m'),
          if (alert['assignedTo'] != null)
            _buildDetailRow('Assigned To', alert['assignedTo'] as String),
          if (alert['notes'] != null && (alert['notes'] as String).isNotEmpty)
            _buildDetailRow('Notes', alert['notes'] as String),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              '$label:',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'person_add',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              title: const Text('Assign to User'),
              onTap: () {
                Navigator.pop(context);
                onAssign?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'note_add',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              title: const Text('Add Notes'),
              onTap: () {
                Navigator.pop(context);
                onAddNotes?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'file_download',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              title: const Text('Export Alert'),
              onTap: () {
                Navigator.pop(context);
                onExport?.call();
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return AppTheme.lightTheme.colorScheme.error;
      case 'high':
        return const Color(0xFFFF9800); // Orange
      case 'medium':
        return const Color(0xFFFFC107); // Amber
      case 'low':
        return AppTheme.lightTheme.colorScheme.tertiary;
      default:
        return AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppTheme.lightTheme.colorScheme.error;
      case 'acknowledged':
        return const Color(0xFFFF9800); // Orange
      case 'resolved':
        return AppTheme.lightTheme.colorScheme.tertiary;
      default:
        return AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
