import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/mock_data.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapController = MapController();
  bool _loading = false;

  Future<void> _openInOpenStreetMap() async {
    final uri = Uri.parse(
      'https://www.openstreetmap.org/#map=14/${MockData.trujilloLat}/${MockData.trujilloLng}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = LatLng(MockData.trujilloLat, MockData.trujilloLng);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final tiendas = AppState.instance.tiendas;
        return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const DonappBackButton(),
        title: const Text('Mapa de ofertas'),
        actions: [
          IconButton(
            tooltip: 'Abrir en OpenStreetMap',
            icon: const Icon(Icons.open_in_new),
            onPressed: _openInOpenStreetMap,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 14,
              onMapReady: () => setState(() => _loading = false),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.grupo3.donapp_access',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.person_pin_circle, color: AppColors.blue, size: 40),
                  ),
                  ...tiendas.map((t) => Marker(
                    point: LatLng(t.lat, t.lng),
                    width: 120,
                    height: 60,
                    child: GestureDetector(
                      onTap: () {
                        AppState.instance.recordTiendaVisit(t.id);
                        context.push('/client/store/${t.id}');
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${t.nombre}\n${t.ofertasActivas} ofertas',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.bg, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const Icon(Icons.location_on, color: AppColors.primaryFixed, size: 28),
                        ],
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
          if (_loading)
            const Center(child: CircularProgressIndicator(color: AppColors.primaryFixed)),
          Positioned(
            right: 16,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton(
                  heroTag: 'loc',
                  backgroundColor: AppColors.surface,
                  onPressed: () {
                    _mapController.move(center, 14);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Centrado en Trujillo (demo)')),
                    );
                  },
                  child: const Icon(Icons.my_location, color: AppColors.primaryFixed),
                ),
                const SizedBox(height: 12),
                FloatingActionButton.extended(
                  heroTag: 'osm',
                  backgroundColor: AppColors.secondary,
                  onPressed: _openInOpenStreetMap,
                  icon: const Icon(Icons.map),
                  label: const Text('OpenStreetMap'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}
