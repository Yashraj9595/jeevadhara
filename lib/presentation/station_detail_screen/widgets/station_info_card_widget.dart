import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class StationInfoCardWidget extends StatelessWidget {
  final Map<String, dynamic> stationData;

  const StationInfoCardWidget({
    Key? key,
    required this.stationData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.elevationShadow(1, isLight: !isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Station ID: ${stationData["stationId"]}',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: isDarkMode
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      stationData["name"] as String,
                      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                        color: isDarkMode
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: (stationData["isRealTime"] as bool)
                      ? AppTheme.successLight.withValues(alpha: 0.1)
                      : AppTheme.warningLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (stationData["isRealTime"] as bool)
                        ? AppTheme.successLight
                        : AppTheme.warningLight,
                    width: 1,
                  ),
                ),
                child: Text(
                  (stationData["isRealTime"] as bool)
                      ? 'Real-time'
                      : 'Simulated',
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: (stationData["isRealTime"] as bool)
                        ? AppTheme.successLight
                        : AppTheme.warningLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Coordinates',
                  '${stationData["latitude"]}, ${stationData["longitude"]}',
                  isDarkMode,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildInfoItem(
                  'Elevation',
                  '${stationData["elevation"]} m',
                  isDarkMode,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildInfoItem(
            'Last Reading',
            stationData["lastReading"] as String,
            isDarkMode,
          ),
          SizedBox(height: 1.h),
          _buildInfoItem(
            'Updated',
            stationData["lastUpdated"] as String,
            isDarkMode,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            color: isDarkMode
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: isDarkMode
                ? AppTheme.textPrimaryDark
                : AppTheme.textPrimaryLight,
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ],
    );
  }
}
