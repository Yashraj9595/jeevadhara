import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class HistoricalDataWidget extends StatefulWidget {
  final List<Map<String, dynamic>> historicalData;

  const HistoricalDataWidget({
    Key? key,
    required this.historicalData,
  }) : super(key: key);

  @override
  State<HistoricalDataWidget> createState() => _HistoricalDataWidgetState();
}

class _HistoricalDataWidgetState extends State<HistoricalDataWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.elevationShadow(1, isLight: !isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Historical Data',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: isDarkMode
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${widget.historicalData.length} records',
                        style:
                            AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          color: isDarkMode
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      CustomIconWidget(
                        iconName: _isExpanded ? 'expand_less' : 'expand_more',
                        color: isDarkMode
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        size: 24,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Container(
              width: double.infinity,
              height: 1,
              color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
            ),
            Container(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  _buildTableHeader(isDarkMode),
                  SizedBox(height: 1.h),
                  Container(
                    constraints: BoxConstraints(maxHeight: 40.h),
                    child: SingleChildScrollView(
                      child: Column(
                        children: widget.historicalData
                            .take(20)
                            .map((data) => _buildTableRow(data, isDarkMode))
                            .toList(),
                      ),
                    ),
                  ),
                  if (widget.historicalData.length > 20) ...[
                    SizedBox(height: 2.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.primaryLight,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Showing 20 of ${widget.historicalData.length} records',
                        style:
                            AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.primaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTableHeader(bool isDarkMode) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
      decoration: BoxDecoration(
        color: isDarkMode
            ? AppTheme.primaryDark.withValues(alpha: 0.1)
            : AppTheme.primaryLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Date',
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Time',
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Level (m)',
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              'Status',
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(Map<String, dynamic> data, bool isDarkMode) {
    final String status = data["status"] as String;
    final Color statusColor = _getStatusColor(status);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
      margin: EdgeInsets.only(bottom: 0.5.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              data["date"] as String,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              data["time"] as String,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isDarkMode
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              (data["waterLevel"] as double).toStringAsFixed(2),
              style: AppTheme.dataTextStyle(
                isLight: !isDarkMode,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.2.h),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: statusColor,
                  width: 0.5,
                ),
              ),
              child: Text(
                status.substring(0, 1).toUpperCase(),
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 10.sp,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'normal':
        return AppTheme.successLight;
      case 'low':
        return AppTheme.warningLight;
      case 'critical':
        return AppTheme.errorLight;
      case 'high':
        return AppTheme.primaryLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }
}
