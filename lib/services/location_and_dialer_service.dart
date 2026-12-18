import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:dr_pro/models/doctor_models.dart';

enum LocationDetectionStatus { granted, denied, serviceDisabled, unavailable }

class LocationDetectionResult {
  const LocationDetectionResult({required this.status, this.location});

  final LocationDetectionStatus status;
  final LocationInfo? location;
}

/// Handles real device location permission + reverse geocoding and device dialer calls.
abstract final class LocationAndDialerService {
  /// Requests location permission and detects City, District, State, and PIN Code.
  static Future<LocationDetectionResult> detectDeviceLocation() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationDetectionResult(
          status: LocationDetectionStatus.serviceDisabled,
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationDetectionResult(
          status: LocationDetectionStatus.denied,
        );
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      final List<Placemark> placemarks = await Geocoding()
          .placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isEmpty) {
        return const LocationDetectionResult(
          status: LocationDetectionStatus.unavailable,
        );
      }

      final Placemark place = placemarks.first;
      final String city = (place.locality?.trim().isNotEmpty ?? false)
          ? place.locality!.trim()
          : (place.subLocality?.trim().isNotEmpty ?? false)
          ? place.subLocality!.trim()
          : 'Barasat';
      final String district =
          (place.subAdministrativeArea?.trim().isNotEmpty ?? false)
          ? place.subAdministrativeArea!.trim()
          : city;
      final String state =
          (place.administrativeArea?.trim().isNotEmpty ?? false)
          ? place.administrativeArea!.trim()
          : 'West Bengal';
      final String? pin = (place.postalCode?.trim().isNotEmpty ?? false)
          ? place.postalCode!.trim()
          : null;

      return LocationDetectionResult(
        status: LocationDetectionStatus.granted,
        location: LocationInfo(
          city: city,
          district: district,
          state: state,
          pinCode: pin,
          isAutoDetected: true,
        ),
      );
    } on MissingPluginException {
      return const LocationDetectionResult(
        status: LocationDetectionStatus.unavailable,
      );
    } catch (_) {
      return const LocationDetectionResult(
        status: LocationDetectionStatus.unavailable,
      );
    }
  }

  /// Launches the Android/device phone dialer without faking a call-success message.
  static Future<bool> launchDialer(String phoneNumber) async {
    final String sanitized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (sanitized.isEmpty) {
      return false;
    }

    final Uri uri = Uri(scheme: 'tel', path: sanitized);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
