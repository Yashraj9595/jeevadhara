import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MapControlsWidget extends StatelessWidget {
  final VoidCallback onLocationTap;
  final VoidCallback onLayerToggle;
  final String currentMapType;

  const MapControlsWidget({
    super.key,
    required this.onLocationTap,
    required this.onLayerToggle,
    required this.currentMapType,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 4.w,
      top: 20.h,
      child: Column(
        children: [
          _buildControlButton(
            icon: 'layers',
            onTap: onLayerToggle,
            tooltip: 'Map Type: $currentMapType',
          ),
          SizedBox(height: 2.h),
          _buildControlButton(
            icon: 'my_location',
            onTap: onLocationTap,
            tooltip: 'My Location',
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required String icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: AppTheme.elevationShadow(2, isLight: true),
          ),
          child: Center(
            child: CustomIconWidget(
              iconName: icon,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
