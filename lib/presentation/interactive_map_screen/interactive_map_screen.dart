import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/bottom_navigation_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';
import './widgets/map_controls_widget.dart';
import './widgets/map_search_bar_widget.dart';
import './widgets/nearby_stations_sheet_widget.dart';
import './widgets/station_marker_popup_widget.dart';

class InteractiveMapScreen extends StatefulWidget {
  const InteractiveMapScreen({super.key});

  @override
  State<InteractiveMapScreen> createState() => _InteractiveMapScreenState();
}

class _InteractiveMapScreenState extends State<InteractiveMapScreen> {
  GoogleMapController? _mapController;
  final TextEditingController _searchController = TextEditingController();

  // Map state
  MapType _currentMapType = MapType.normal;
  LatLng _currentPosition = const LatLng(20.5937, 78.9629); // Center of India
  Set<Marker> _markers = {};
  Map<String, dynamic>? _selectedStation;
  bool _showStationPopup = false;

  // Filter state
  Map<String, dynamic> _currentFilters = {
    'state': 'All States',
    'district': 'All Districts',
    'status': 'All Status',
    'timeRange': 'Last 24 Hours',
    'realTimeOnly': false,
  };

  // Navigation state
  int _currentNavIndex = 1; // Map tab is active

  // Mock DWLR station data
  final List<Map<String, dynamic>> _stationData = [
    {
      "id": "DWLR001",
      "latitude": 28.6139,
      "longitude": 77.2090,
      "waterLevel": 12.5,
      "status": "normal",
      "isRealTime": true,
      "lastUpdated": "2 mins ago",
      "state": "Delhi",
      "district": "New Delhi",
      "distance": 0.5,
    },
    {
      "id": "DWLR002",
      "latitude": 19.0760,
      "longitude": 72.8777,
      "waterLevel": 8.2,
      "status": "watch",
      "isRealTime": false,
      "lastUpdated": "15 mins ago",
      "state": "Maharashtra",
      "district": "Mumbai",
      "distance": 1.2,
    },
    {
      "id": "DWLR003",
      "latitude": 13.0827,
      "longitude": 80.2707,
      "waterLevel": 5.1,
      "status": "critical",
      "isRealTime": true,
      "lastUpdated": "5 mins ago",
      "state": "Tamil Nadu",
      "district": "Chennai",
      "distance": 2.8,
    },
    {
      "id": "DWLR004",
      "latitude": 22.5726,
      "longitude": 88.3639,
      "waterLevel": 15.8,
      "status": "normal",
      "isRealTime": true,
      "lastUpdated": "1 min ago",
      "state": "West Bengal",
      "district": "Kolkata",
      "distance": 0.8,
    },
    {
      "id": "DWLR005",
      "latitude": 12.9716,
      "longitude": 77.5946,
      "waterLevel": 7.3,
      "status": "watch",
      "isRealTime": false,
      "lastUpdated": "22 mins ago",
      "state": "Karnataka",
      "district": "Bangalore",
      "distance": 3.5,
    },
    {
      "id": "DWLR006",
      "latitude": 26.9124,
      "longitude": 75.7873,
      "waterLevel": 3.2,
      "status": "critical",
      "isRealTime": true,
      "lastUpdated": "8 mins ago",
      "state": "Rajasthan",
      "district": "Jaipur",
      "distance": 4.2,
    },
    {
      "id": "DWLR007",
      "latitude": 17.3850,
      "longitude": 78.4867,
      "waterLevel": 11.7,
      "status": "normal",
      "isRealTime": false,
      "lastUpdated": "18 mins ago",
      "state": "Telangana",
      "district": "Hyderabad",
      "distance": 1.9,
    },
    {
      "id": "DWLR008",
      "latitude": 23.0225,
      "longitude": 72.5714,
      "waterLevel": 6.8,
      "status": "watch",
      "isRealTime": true,
      "lastUpdated": "12 mins ago",
      "state": "Gujarat",
      "district": "Ahmedabad",
      "distance": 2.1,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    await _requestLocationPermission();
    _createMarkers();
  }

  Future<void> _requestLocationPermission() async {
    if (kIsWeb) return;

    final status = await Permission.location.request();
    if (status.isGranted) {
      // Location permission granted
    }
  }

  void _createMarkers() {
    final Set<Marker> markers = {};

    for (final station in _stationData) {
      if (_shouldShowStation(station)) {
        markers.add(
          Marker(
            markerId: MarkerId(station['id'] as String),
            position: LatLng(
              station['latitude'] as double,
              station['longitude'] as double,
            ),
            icon: _getMarkerIcon(station['status'] as String),
            onTap: () => _onMarkerTapped(station),
            infoWindow: InfoWindow(
              title: 'Station ${station['id']}',
              snippet: 'Water Level: ${station['waterLevel']} m',
            ),
          ),
        );
      }
    }

    setState(() {
      _markers = markers;
    });
  }

  BitmapDescriptor _getMarkerIcon(String status) {
    switch (status.toLowerCase()) {
      case 'normal':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case 'watch':
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange);
      case 'critical':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      default:
        return BitmapDescriptor.defaultMarker;
    }
  }

  bool _shouldShowStation(Map<String, dynamic> station) {
    // Apply filters
    if (_currentFilters['state'] != 'All States' &&
        station['state'] != _currentFilters['state']) {
      return false;
    }

    if (_currentFilters['district'] != 'All Districts' &&
        station['district'] != _currentFilters['district']) {
      return false;
    }

    if (_currentFilters['status'] != 'All Status' &&
        station['status'] != _currentFilters['status']?.toLowerCase()) {
      return false;
    }

    if (_currentFilters['realTimeOnly'] == true &&
        station['isRealTime'] != true) {
      return false;
    }

    return true;
  }

  void _onMarkerTapped(Map<String, dynamic> station) {
    setState(() {
      _selectedStation = station;
      _showStationPopup = true;
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _toggleMapType() {
    setState(() {
      _currentMapType = _currentMapType == MapType.normal
          ? MapType.satellite
          : _currentMapType == MapType.satellite
              ? MapType.terrain
              : MapType.normal;
    });
  }

  String get _mapTypeString {
    switch (_currentMapType) {
      case MapType.satellite:
        return 'Satellite';
      case MapType.terrain:
        return 'Terrain';
      default:
        return 'Street';
    }
  }

  void _centerOnUserLocation() async {
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition, 15.0),
      );
    }
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) return;

    // Filter stations based on search query
    final filteredStations = _stationData.where((station) {
      final stationId = (station['id'] as String).toLowerCase();
      final state = (station['state'] as String).toLowerCase();
      final district = (station['district'] as String).toLowerCase();
      final searchQuery = query.toLowerCase();

      return stationId.contains(searchQuery) ||
          state.contains(searchQuery) ||
          district.contains(searchQuery);
    }).toList();

    if (filteredStations.isNotEmpty) {
      final firstStation = filteredStations.first;
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(
            firstStation['latitude'] as double,
            firstStation['longitude'] as double,
          ),
          15.0,
        ),
      );
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        currentFilters: _currentFilters,
        onFiltersApplied: (filters) {
          setState(() {
            _currentFilters = filters;
          });
          _createMarkers();
        },
      ),
    );
  }

  void _showNearbyStationsSheet() {
    // Sort stations by distance
    final nearbyStations = List<Map<String, dynamic>>.from(_stationData);
    nearbyStations.sort(
        (a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NearbyStationsSheetWidget(
        nearbyStations: nearbyStations.take(10).toList(),
        onStationTap: (station) {
          Navigator.pop(context);
          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(
                station['latitude'] as double,
                station['longitude'] as double,
              ),
              15.0,
            ),
          );
          _onMarkerTapped(station);
        },
      ),
    );
  }

  void _onStationViewDetails() {
    Navigator.pushNamed(
      context,
      '/station-detail-screen',
      arguments: _selectedStation,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Google Map
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: _currentPosition,
                zoom: 6.0,
              ),
              mapType: _currentMapType,
              markers: _markers,
              myLocationEnabled: !kIsWeb,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              onTap: (_) {
                setState(() {
                  _showStationPopup = false;
                  _selectedStation = null;
                });
              },
              onLongPress: (LatLng position) {
                // Admin users can add custom monitoring points
                _showAddMonitoringPointDialog(position);
              },
            ),

            // Search bar
            Positioned(
              top: 2.h,
              left: 0,
              right: 0,
              child: MapSearchBarWidget(
                searchController: _searchController,
                onFilterTap: _showFilterBottomSheet,
                onSearchChanged: _onSearchChanged,
              ),
            ),

            // Map controls
            MapControlsWidget(
              onLocationTap: _centerOnUserLocation,
              onLayerToggle: _toggleMapType,
              currentMapType: _mapTypeString,
            ),

            // Station popup
            if (_showStationPopup && _selectedStation != null)
              Positioned(
                bottom: 15.h,
                left: 0,
                right: 0,
                child: StationMarkerPopupWidget(
                  stationData: _selectedStation!,
                  onViewDetails: _onStationViewDetails,
                  onClose: () {
                    setState(() {
                      _showStationPopup = false;
                      _selectedStation = null;
                    });
                  },
                ),
              ),

            // Floating action button for nearby stations
            Positioned(
              bottom: 12.h,
              right: 4.w,
              child: FloatingActionButton(
                onPressed: _showNearbyStationsSheet,
                child: CustomIconWidget(
                  iconName: 'near_me',
                  color: AppTheme.lightTheme.colorScheme.onSecondary,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
      ),
    );
  }

  void _showAddMonitoringPointDialog(LatLng position) {
    // Only show for admin users - simplified for demo
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Monitoring Point'),
        content: Text(
          'Add a custom monitoring point at:\n'
          'Lat: ${position.latitude.toStringAsFixed(4)}\n'
          'Lng: ${position.longitude.toStringAsFixed(4)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Add custom monitoring point logic here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Custom monitoring point added'),
                ),
              );
            },
            child: Text('Add Point'),
          ),
        ],
      ),
    );
  }
}
