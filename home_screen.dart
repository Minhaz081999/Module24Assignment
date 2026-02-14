import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../location_service.dart';

class HS extends StatefulWidget {
  const HS({super.key});

  @override
  State<HS> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HS> {

  late GoogleMapController _mapController;

  LatLng? _currentPosition;
  StreamSubscription<Position>? _locationSubscription;

  final LocationService _locationService = LocationService();

  final List<LatLng> _polylineCoordinates = [];

  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _startTracking();
  }

  void _startTracking() {
    _locationService.handleLocationPermission(onSuccess: () {

      _locationSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 0,
          timeLimit: Duration(seconds: 10),
        ),
      ).listen((Position position) {

        _currentPosition = LatLng(
          position.latitude,
          position.longitude,
        ) as LatLng?;


        LatLng newLatLng = LatLng(
          position.latitude,
          position.longitude,
        );

        setState(() {

          // Add new location to polyline list
          _polylineCoordinates.add(newLatLng);

          // Update marker
          _markers = {
            Marker(
              markerId: const MarkerId("my_current_location"),
              position: newLatLng,
              infoWindow: InfoWindow(
                title: "My current location",
                snippet:
                "Lat: ${position.latitude}, Lng: ${position.longitude}",
              ),
            ),
          };

          // Update polyline
          _polylines = {
            Polyline(
              polylineId: const PolylineId("live_tracking"),
              points: _polylineCoordinates,
              color: Colors.blue,
              width: 5,
            ),
          };
        });

        // Smooth camera animation
        _mapController.animateCamera(
          // CameraUpdate.newCameraPosition(
          //   CameraPosition(
          //     target: newLatLng,
          //     zoom: 18,
          //   ),
          // ),
          CameraUpdate.newLatLng(_currentPosition!),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Google Maps Tracking App"),
        centerTitle: true,
      ),
      body: _currentPosition == null
              ? const Center(child: CircularProgressIndicator())
              :
      GoogleMap(
        initialCameraPosition:  CameraPosition(
          target: _currentPosition!,
          zoom: 18,
        ),
        // zoom in/out using Finger
        zoomGesturesEnabled: true,
        // zoom in/out using Buttons-> plus(+) and minus(-)
        zoomControlsEnabled: true,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        markers: _markers,
        polylines: _polylines,
        onMapCreated: (controller) {
          _mapController = controller;
        },
      ),
    );
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }
}
// App Start
// ↓
// Permission Check
// ↓
// GPS Check
// ↓
// Start Stream
// ↓
// Every 10 sec:
// Get Position
// ↓
// Add to List
// ↓
// Update Marker
// ↓
// Update Polyline
// ↓
// Animate Camera
