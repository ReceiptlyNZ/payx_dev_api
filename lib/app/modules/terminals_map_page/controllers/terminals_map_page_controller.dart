import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/controller.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TerminalsMapPageController extends GetxController {
  final ServerController serverController = ServerController.instance;

  // Observable markers set
  Rx<Set<Marker>> markers = Rx<Set<Marker>>({});
  Rx<LatLng> centerLocation = LatLng(
    -36.86667,
    174.76667,
  ).obs; // New Zealand default (centered)
  RxDouble zoom = 5.5.obs;
  RxInt validLocations = 0.obs;

  GoogleMapController? mapController;

  // (WIP) Initializes controller, loads terminal markers, and sets up reactive listener for terminal changes
  @override
  void onInit() {
    super.onInit();
    loadTerminalMarkers();

    // Listen to terminal changes and update markers
    ever(serverController.terminals, (_) => loadTerminalMarkers());
  }

  // (WIP) Disposes map controller on controller close
  @override
  void onClose() {
    mapController?.dispose();
    super.onClose();
  }

  // (WIP) Stores Google Maps controller reference when map is created
  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  // (WIP) Loads terminal markers from terminals with GPS data, calculates center/zoom, and applies color coding by payment provider
  /// Load terminal markers from terminals with location data
  void loadTerminalMarkers() {
    // Filter terminals with location data
    final terminalsWithLocation = serverController.terminals
        .where(
          (terminal) =>
              terminal.latLong != null &&
              terminal.latLong!.isNotEmpty &&
              (terminal.deleted == null || terminal.deleted == false),
        )
        .toList();

    if (terminalsWithLocation.isEmpty) {
      markers.value = {};
      validLocations.value = 0;
      return;
    }

    // Create markers
    Set<Marker> newMarkers = {};
    double totalLat = 0;
    double totalLng = 0;
    int validCount = 0;

    for (var terminal in terminalsWithLocation) {
      try {
        var latLongData = terminal.latLong;
        double? lat, lng;

        // Handle different latLong data formats
        if (latLongData is Map) {
          // Primary format: {latitude: ..., longitude: ...}
          lat =
              _parseDouble(latLongData['latitude']) ??
              _parseDouble(latLongData['lat']);
          lng =
              _parseDouble(latLongData['longitude']) ??
              _parseDouble(latLongData['lng']) ??
              _parseDouble(latLongData['long']);
        }

        if (lat != null && lng != null) {
          totalLat += lat;
          totalLng += lng;
          validCount++;

          // Determine marker color based on payment media (paymentAPP)
          double markerHue;
          String paymentMedia = (terminal.paymentAPP ?? '').toUpperCase();

          if (paymentMedia.contains('PJS')) {
            markerHue = BitmapDescriptor.hueBlue; // PJS = Blue
          } else if (paymentMedia.contains('FLEX')) {
            markerHue = BitmapDescriptor.hueYellow; // FLEX = Yellow
          } else if (paymentMedia.contains('ECG')) {
            markerHue = BitmapDescriptor.hueGreen; // ECG = Green
          } else {
            markerHue = BitmapDescriptor.hueRed; // Default/Unknown = Red
          }

          newMarkers.add(
            Marker(
              markerId: MarkerId(terminal.id ?? 'terminal_$validCount'),
              position: LatLng(lat, lng),
              infoWindow: InfoWindow(
                title: terminal.deviceName ?? 'Terminal',
                snippet:
                    '${terminal.location ?? 'No location'}\n'
                    'Payment: ${terminal.paymentAPP ?? 'Unknown'}\n'
                    'Last seen: ${_formatDateTime(terminal.lastSeen)}',
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(markerHue),
            ),
          );
        }
      } catch (e) {
        // Skip invalid location data
        continue;
      }
    }

    markers.value = newMarkers;
    validLocations.value = validCount;

    // Calculate center location
    if (validCount > 0) {
      centerLocation.value = LatLng(
        totalLat / validCount,
        totalLng / validCount,
      );

      // Adjust zoom based on number of terminals
      if (validCount == 1) {
        zoom.value = 12.0;
      } else if (validCount <= 5) {
        zoom.value = 9.0;
      } else {
        zoom.value = 5.5;
      }
    }
  }

  // (WIP) Parses various types (double, int, String) to double for GPS coordinates
  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // (WIP) Formats DateTime to 'day/month/year hour:minute' string or 'Unknown'
  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'Unknown';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // (WIP) Returns list of terminals that have valid GPS location data and are not deleted
  /// Get list of terminals with valid locations
  List<EftposTerminal> getTerminalsWithLocation() {
    return serverController.terminals
        .where(
          (terminal) =>
              terminal.latLong != null &&
              terminal.latLong!.isNotEmpty &&
              (terminal.deleted == null || terminal.deleted == false),
        )
        .toList();
  }
}
