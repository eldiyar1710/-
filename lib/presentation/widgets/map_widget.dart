import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/pasture.dart';
import 'zoom_controls.dart';

class MapWidget extends StatelessWidget {
  final List<Pasture> pastures;
  final MapController mapController;

  const MapWidget({
    super.key,
    required this.pastures,
    required this.mapController,
  });

  @override
  Widget build(BuildContext context) {
    // Вычисляем центр карты на основе полигонов, если они есть
    LatLng initialCenter = const LatLng(48.0196, 66.9237); // Центр Казахстана
    double initialZoom = 6.0;
    
    if (pastures.isNotEmpty) {
      // Находим границы всех полигонов
      double minLat = double.infinity;
      double maxLat = -double.infinity;
      double minLon = double.infinity;
      double maxLon = -double.infinity;
      
      for (var pasture in pastures) {
        for (var coord in pasture.coordinates) {
          // Проверяем валидность координат перед использованием
          if (coord.latitude >= -90 && coord.latitude <= 90 &&
              coord.longitude >= -180 && coord.longitude <= 180) {
            if (coord.latitude < minLat) minLat = coord.latitude;
            if (coord.latitude > maxLat) maxLat = coord.latitude;
            if (coord.longitude < minLon) minLon = coord.longitude;
            if (coord.longitude > maxLon) maxLon = coord.longitude;
          }
        }
      }
      
      if (minLat != double.infinity) {
        initialCenter = LatLng(
          (minLat + maxLat) / 2,
          (minLon + maxLon) / 2,
        );
        // Вычисляем приблизительный zoom на основе размера области
        final latDiff = maxLat - minLat;
        final lonDiff = maxLon - minLon;
        final maxDiff = latDiff > lonDiff ? latDiff : lonDiff;
        
        if (maxDiff > 20) initialZoom = 4.0;
        else if (maxDiff > 10) initialZoom = 5.0;
        else if (maxDiff > 5) initialZoom = 6.0;
        else if (maxDiff > 2) initialZoom = 7.0;
        else initialZoom = 8.0;
      }
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: initialZoom,
            minZoom: 4.0,
            maxZoom: 18.0,
            backgroundColor: const Color(0xFFF5F5F5), // Офлайн фон - светло-серый
          ),
          children: [
            // Убрали TileLayer - работаем полностью офлайн без интернета
            // Фон задается через backgroundColor в MapOptions
            if (pastures.isNotEmpty)
              PolygonLayer(
                polygons: pastures.where((p) => p.coordinates.isNotEmpty).map((pasture) {
                  // Получаем номер пастбища из properties или используем id
                  final pastureNumber = pasture.properties?['number']?.toString() ??
                                       pasture.properties?['Number']?.toString() ??
                                       pasture.properties?['NUMBER']?.toString() ??
                                       pasture.properties?['objectid']?.toString() ??  // Используем objectid из GeoServer
                                       pasture.properties?['id']?.toString() ??
                                       pasture.id.toString();

                  return Polygon(
                    points: pasture.coordinates,
                    color: const Color(0xFF4CAF50).withOpacity(0.3),
                    borderColor: const Color(0xFF2E7D32),
                    borderStrokeWidth: 2.0,
                    label: pastureNumber,
                    labelPlacement: PolygonLabelPlacement.centroid,
                    labelStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      shadows: [
                        Shadow(
                          color: Colors.white,
                          blurRadius: 3,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 110, // поднимаем, чтобы не перекрывать карточку "Найдено пастбищ"
          child: ZoomControls(
            mapController: mapController,
            minZoom: 4.0,
            maxZoom: 18.0,
          ),
        ),
      ],
    );
  }
}
