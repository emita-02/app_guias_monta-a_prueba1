import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rescate_montana/core/config/open_street_map_config.dart';

class OpenStreetMapView extends StatelessWidget {
  const OpenStreetMapView({
    super.key,
    required this.location,
    this.initialZoom = 14,
  });

  final LatLng location;
  final double initialZoom;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(initialCenter: location, initialZoom: initialZoom),
      children: [
        TileLayer(
          urlTemplate: OpenStreetMapConfig.tileUrlTemplate,
          userAgentPackageName: OpenStreetMapConfig.userAgentPackageName,
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: location,
              width: 40,
              height: 40,
              child: const Icon(
                Icons.location_pin,
                color: Colors.red,
                size: 40,
              ),
            ),
          ],
        ),
        SimpleAttributionLayer.singleLink(
          text: '© ${OpenStreetMapConfig.attribution}',
        ),
      ],
    );
  }
}
