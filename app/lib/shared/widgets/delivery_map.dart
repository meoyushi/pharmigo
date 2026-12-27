import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/models.dart';

// Demo coordinates (Nagpur). Replace with real values from the backend.
const _pharmacy = LatLng(21.1458, 79.0882);
const _hospitals = {
  'h1': LatLng(21.1290, 79.0980),
  'h2': LatLng(21.1400, 79.0720),
  'custom': LatLng(21.1350, 79.0800),
};
const _demoTrip = Duration(seconds: 60);

/// Pharmacy, hospital and a simulated delivery position on OpenStreetMap.
class DeliveryMap extends StatefulWidget {
  final Order order;

  const DeliveryMap({super.key, required this.order});

  @override
  State<DeliveryMap> createState() => _DeliveryMapState();
}

class _DeliveryMapState extends State<DeliveryMap> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {});
      if (_progress >= 1) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Based on dispatch time, so patient and pharmacist see the same position.
  double get _progress {
    final start = widget.order.dispatchedAt;
    if (start == null) return 0;
    final elapsed = DateTime.now().difference(start).inMilliseconds;
    return (elapsed / _demoTrip.inMilliseconds).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final destination = _hospitals[widget.order.hospital.id];
    if (destination == null) {
      return const Text('No map location for this hospital.');
    }
    final t = _progress;
    final courier = LatLng(
      _pharmacy.latitude + (destination.latitude - _pharmacy.latitude) * t,
      _pharmacy.longitude + (destination.longitude - _pharmacy.longitude) * t,
    );
    final colors = Theme.of(context).colorScheme;

    Marker pin(LatLng point, IconData icon, Color color, String label) {
      return Marker(
        point: point,
        width: 40,
        height: 40,
        child: Tooltip(
          message: label,
          child: CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 260,
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: CameraFit.coordinates(
                  coordinates: [_pharmacy, destination],
                  padding: const EdgeInsets.all(48),
                ),
                // Single-finger drag is left to the surrounding list.
                interactionOptions: const InteractionOptions(
                  flags:
                      InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.pharmigo.app',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [_pharmacy, destination],
                      strokeWidth: 4,
                      color: colors.primary,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    pin(
                      _pharmacy,
                      Icons.local_pharmacy,
                      Colors.green.shade700,
                      'Pharmacy',
                    ),
                    pin(
                      destination,
                      Icons.local_hospital,
                      Colors.red.shade700,
                      widget.order.hospital.name,
                    ),
                    pin(
                      courier,
                      Icons.delivery_dining,
                      Colors.blue.shade800,
                      'Delivery partner',
                    ),
                  ],
                ),
                SimpleAttributionLayer.singleLink(
                  text: '© OpenStreetMap contributors',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          t >= 1
              ? 'Arrived at ${widget.order.hospital.name} (simulated)'
              : 'On the way: ${(t * 100).round()}% (simulated)',
        ),
      ],
    );
  }
}
