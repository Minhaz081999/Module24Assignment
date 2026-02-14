import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';

class LocationService {

  Future<void> handleLocationPermission({
    required VoidCallback onSuccess,
  }) async {

    LocationPermission permission = await Geolocator.checkPermission();

    if (_isPermissionGranted(permission)) {
      await _checkGps(onSuccess);
    } else {
      permission = await Geolocator.requestPermission();
      if (_isPermissionGranted(permission)) {
        await _checkGps(onSuccess);
      }
    }
  }

  Future<void> _checkGps(VoidCallback onSuccess) async {
    final bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();

    if (isGpsEnabled) {
      onSuccess();
    } else {
      await Geolocator.openLocationSettings();
    }
  }

  bool _isPermissionGranted(LocationPermission permission) {
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
