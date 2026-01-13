import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/pasture.dart';
import 'zoom_controls.dart';
import '../../core/utils/simplify.dart';
import 'package:kazakhstan_pastures_map/presentation/widgets/caching_tile_provider.dart';
import 'package:kazakhstan_pastures_map/presentation/theme/app_theme.dart';

enum BaseLayerType { none, osm, topo, satellite }

class MapWidget extends StatelessWidget {
  final List<Pasture> pastures;
  final MapController mapController;
  final BaseLayerType baseLayer;
  final int? selectedPastureId;
  final String? tileCacheDir;
  final LatLngBounds? selectionBounds;
  final double? currentZoom;
  final Function(Pasture)? onPastureTap;

  const MapWidget({
    super.key,
    required this.pastures,
    required this.mapController,
    this.baseLayer = BaseLayerType.none,
    this.selectedPastureId,
    this.tileCacheDir,
    this.selectionBounds,
    this.currentZoom,
    this.onPastureTap,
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
        for (var polygon in pasture.coordinates) {
          for (var coord in polygon) {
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
      }
      
      if (minLat != double.infinity) {
        initialCenter = LatLng(
          (minLat + maxLat) / 2,
          (minLon + maxLon) / 2,
        );
        final latDiff = maxLat - minLat;
        final lonDiff = maxLon - minLon;
        final maxDiff = latDiff > lonDiff ? latDiff : lonDiff;
        
        if (maxDiff > 20) {
          initialZoom = 4.0;
        } else if (maxDiff > 10) {
          initialZoom = 5.0;
        } else if (maxDiff > 5) {
          initialZoom = 6.0;
        } else if (maxDiff > 2) {
          initialZoom = 7.0;
        } else {
          initialZoom = 8.0;
        }
      }
    }

    double toleranceForZoom(double z) {
      if (z <= 4.5) return 0.02;
      if (z <= 5.5) return 0.01;
      if (z <= 6.5) return 0.006;
      if (z <= 7.5) return 0.003;
      return 0.0015;
    }

    // Проверяет, находится ли точка внутри полигона
    bool pointInPolygon(LatLng point, List<LatLng> polygon) {
      bool inside = false;
      for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
        final xi = polygon[i].longitude;
        final yi = polygon[i].latitude;
        final xj = polygon[j].longitude;
        final yj = polygon[j].latitude;
        
        final intersect = ((yi > point.latitude) != (yj > point.latitude)) &&
            (point.longitude < (xj - xi) * (point.latitude - yi) / (yj - yi) + xi);
        if (intersect) inside = !inside;
      }
      return inside;
    }

    // Находит пастбище по координатам клика
    Pasture? findPastureAtPoint(LatLng point) {
      for (var pasture in pastures) {
        for (var polygon in pasture.coordinates) {
          if (pointInPolygon(point, polygon)) {
            return pasture;
          }
        }
      }
      return null;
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
            backgroundColor: AppTheme.mapBackgroundColor,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onTap: (tapPosition, point) {
              if (onPastureTap != null) {
                final pasture = findPastureAtPoint(point);
                if (pasture != null) {
                  onPastureTap!(pasture);
                }
              }
            },
          ),
          children: [
            if (baseLayer != BaseLayerType.none)
              switch (baseLayer) {
                BaseLayerType.osm => TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'kazakhstan_pastures_map',
                    tileProvider: tileCacheDir != null ? CachingTileProvider(tileCacheDir!) : null,
                  ),
                BaseLayerType.topo => TileLayer(
                    urlTemplate: 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                    userAgentPackageName: 'kazakhstan_pastures_map',
                    tileProvider: tileCacheDir != null ? CachingTileProvider(tileCacheDir!) : null,
                  ),
                BaseLayerType.satellite => TileLayer(
                    urlTemplate: 'https://services.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{x}/{y}',
                    userAgentPackageName: 'kazakhstan_pastures_map',
                    tileProvider: tileCacheDir != null ? CachingTileProvider(tileCacheDir!) : null,
                  ),
                BaseLayerType.none => const SizedBox.shrink(),
              },
            if (pastures.isNotEmpty)
              PolygonLayer(
                polygons: pastures.where((p) => p.coordinates.isNotEmpty).expand((pasture) {
                  final zoom = currentZoom ?? initialZoom;
                  final tol = toleranceForZoom(zoom);
                  return pasture.coordinates.map((points) {
                    final simplified = simplifyDouglasPeucker(points, tol);
                    final isSelected = selectedPastureId != null && pasture.id == selectedPastureId;
                    
                    // Получаем код из properties (objectid или другие поля)
                    final labelText = pasture.properties?['objectid']?.toString() ??
                        pasture.properties?['number']?.toString() ??
                        pasture.properties?['Number']?.toString() ??
                        pasture.properties?['NUMBER']?.toString() ??
                        pasture.properties?['id']?.toString() ??
                        pasture.id.toString();
                    
                    // Вычисляем размер шрифта в зависимости от уровня зума
                    // Маленький при малом зуме, увеличивается при приближении
                    double fontSize = 8.0; // Минимальный размер
                    if (zoom >= 7.0) fontSize = 10.0;
                    if (zoom >= 8.0) fontSize = 12.0;
                    if (zoom >= 9.0) fontSize = 14.0;
                    if (zoom >= 10.0) fontSize = 16.0;
                    if (zoom >= 11.0) fontSize = 18.0;
                    if (zoom >= 12.0) fontSize = 20.0;
                    
                    // Современные цвета в стиле 2GIS: светлый зеленый фон, темно-зеленые контуры
                    // Заполнение полигона - немного темнее фона, но светлее контуров
                    final fillColor = isSelected
                        ? const Color(0xFFD32F2F).withValues(alpha: 0.25)
                        : AppTheme.polygonFillColor; // Светло-зеленый заполнение
                    
                    // Контур - темно-зеленый (современный стиль)
                    final borderColor = isSelected 
                        ? const Color(0xFFB71C1C) 
                        : AppTheme.polygonBorderColor; // Темно-зеленый контур
                    
                    return Polygon(
                      points: simplified,
                      color: fillColor,
                      borderColor: borderColor,
                      borderStrokeWidth: isSelected ? 3.0 : 1.0,
                      label: labelText,
                      labelPlacement: PolygonLabelPlacement.centroid,
                      labelStyle: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: fontSize,
                        shadows: const [
                          Shadow(color: Colors.white, blurRadius: 2),
                        ],
                      ),
                    );
                  });
                }).toList(),
              ),
            if (selectionBounds != null)
              PolygonLayer(
                polygons: [
                  Polygon(
                    points: [
                      LatLng(selectionBounds!.south, selectionBounds!.west),
                      LatLng(selectionBounds!.south, selectionBounds!.east),
                      LatLng(selectionBounds!.north, selectionBounds!.east),
                      LatLng(selectionBounds!.north, selectionBounds!.west),
                    ],
                    borderColor: const Color(0xFF1976D2),
                    borderStrokeWidth: 2.0,
                    color: const Color(0xFF1976D2).withValues(alpha: 0.08),
                  ),
                ],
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
