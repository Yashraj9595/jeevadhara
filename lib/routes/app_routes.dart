import 'package:flutter/material.dart';
import '../presentation/dashboard_screen/dashboard_screen.dart';
import '../presentation/interactive_map_screen/interactive_map_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/alerts_management_screen/alerts_management_screen.dart';
import '../presentation/analytics_dashboard_screen/analytics_dashboard_screen.dart';
import '../presentation/station_detail_screen/station_detail_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String dashboard = '/dashboard-screen';
  static const String interactiveMap = '/interactive-map-screen';
  static const String login = '/login-screen';
  static const String alertsManagement = '/alerts-management-screen';
  static const String analyticsDashboard = '/analytics-dashboard-screen';
  static const String stationDetail = '/station-detail-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const LoginScreen(),
    dashboard: (context) => const DashboardScreen(),
    interactiveMap: (context) => const InteractiveMapScreen(),
    login: (context) => const LoginScreen(),
    alertsManagement: (context) => const AlertsManagementScreen(),
    analyticsDashboard: (context) => const AnalyticsDashboardScreen(),
    stationDetail: (context) => const StationDetailScreen(),
    // TODO: Add your other routes here
  };
}
