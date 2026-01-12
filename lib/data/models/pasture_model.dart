import 'dart:convert';
import 'dart:math' as math;
import '../../domain/entities/pasture.dart';
import 'package:latlong2/latlong.dart';

class PastureModel extends Pasture {
  const PastureModel({
    required super.id,
    required super.coordinates,
    super.name,
    super.properties,
  });

  /// Преобразует координаты из Web Mercator (EPSG:3857) в WGS84 (EPSG:4326)
  /// 
  /// Формула преобразования:
  /// - longitude = x / R (в радианах)
  /// - latitude = atan(exp(y / R)) * 2 - PI/2 (в радианах)
  /// где R = 6378137.0 метров (радиус Земли)
  /// 
  /// Пример: координаты из карты http://kazniizhik-pastures.kz/Maps/Modis#map=8/8005189.35/5461779.82/0
  /// преобразуются в ~71.9°E, ~44.1°N (Казахстан)
  static LatLng webMercatorToWgs84(double x, double y) {
    const double earthRadius = 6378137.0; // Радиус Земли в метрах (Web Mercator)
    
    // Преобразование из Web Mercator в WGS84
    // x - долгота в метрах, y - широта в метрах
    final double lonRadians = x / earthRadius;
    final double latRadians = (2 * math.atan(math.exp(y / earthRadius))) - (math.pi / 2);
    
    // Конвертируем из радиан в градусы
    return LatLng(
      latRadians * 180 / math.pi,  // Широта в градусах
      lonRadians * 180 / math.pi,  // Долгота в градусах
    );
  }

  /// Проверяет, являются ли координаты валидными WGS84 координатами
  static bool isValidWgs84(double lat, double lon) {
    return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
  }

  /// Обрабатывает координату: преобразует из Web Mercator если нужно, или возвращает как есть
  static LatLng processCoordinate(double lon, double lat) {
    // Если координаты выходят за пределы WGS84, предполагаем что это Web Mercator
    if (!isValidWgs84(lat, lon)) {
      // Преобразуем из Web Mercator в WGS84
      return webMercatorToWgs84(lon, lat);
    }
    // Если координаты валидные, возвращаем как есть
    return LatLng(lat, lon);
  }

  factory PastureModel.fromJson(Map<String, dynamic> json) {
    const bool debugLogging = false; // включите true для отладки координат

    final coordinates = <LatLng>[];
    int skippedCoords = 0;
    int totalCoords = 0;
    
    // Парсинг GeoJSON геометрии
    if (json['geometry'] != null && json['geometry']['coordinates'] != null) {
      final geometryType = json['geometry']['type'] as String?;
      final coords = json['geometry']['coordinates'];
      
      if (geometryType == 'Polygon' && coords is List) {
        // Для Polygon: coordinates[0] - внешнее кольцо
        final ring = coords[0] as List;
        for (var coord in ring) {
          if (coord is List && coord.length >= 2) {
            // GeoJSON формат: [longitude, latitude]
            final lon = (coord[0] as num).toDouble();
            final lat = (coord[1] as num).toDouble();
            totalCoords++;
            final processedCoord = processCoordinate(lon, lat);
            // Проверяем валидность после обработки
            if (isValidWgs84(processedCoord.latitude, processedCoord.longitude)) {
              coordinates.add(processedCoord);
            } else {
              skippedCoords++;
            }
          }
        }
      } else if (geometryType == 'MultiPolygon' && coords is List) {
        // Для MultiPolygon: обрабатываем все полигоны
        for (var polygon in coords) {
          if (polygon is List && polygon.isNotEmpty) {
            // Берем внешнее кольцо каждого полигона (первый элемент - внешнее кольцо)
            final ring = polygon[0] as List;
            for (var coord in ring) {
              if (coord is List && coord.length >= 2) {
                // GeoJSON формат: [longitude, latitude]
                final lon = (coord[0] as num).toDouble();
                final lat = (coord[1] as num).toDouble();
                totalCoords++;
                final processedCoord = processCoordinate(lon, lat);
                // Проверяем валидность после обработки
                if (isValidWgs84(processedCoord.latitude, processedCoord.longitude)) {
                  coordinates.add(processedCoord);
                } else {
                  skippedCoords++;
                }
              }
            }
          }
        }
      }
    }
    
    // Минимизируем логирование, чтобы не перегружать симулятор
    if (debugLogging) {
      if (coordinates.isEmpty && totalCoords > 0) {
        print('⚠️ PastureModel: Все $totalCoords координат были отфильтрованы для feature ${json['id']}');
      } else if (coordinates.isNotEmpty) {
        print('✅ PastureModel: Обработано ${coordinates.length} из $totalCoords координат для feature ${json['id']}');
      }
    }

    // Получаем ID из properties
    final properties = json['properties'] as Map<String, dynamic>?;
    int? id;
    if (properties != null) {
      // Пробуем разные варианты названий полей для ID
      id = properties['objectid'] as int? ??  // Основной ID из GeoServer
            properties['id'] as int? ?? 
            properties['ID'] as int? ?? 
            properties['fid'] as int? ??
            (properties['objectid'] != null ? int.tryParse(properties['objectid'].toString()) : null) ??
            (properties['id'] != null ? int.tryParse(properties['id'].toString()) : null) ??
            (properties['ID'] != null ? int.tryParse(properties['ID'].toString()) : null);
    }
    
    // Если ID не найден, пытаемся извлечь из строкового id feature (например "pasturepol.1" -> 1)
    if (id == null || id == 0) {
      final featureId = json['id']?.toString();
      if (featureId != null && featureId.contains('.')) {
        final parts = featureId.split('.');
        if (parts.length > 1) {
          id = int.tryParse(parts.last);
        }
      }
    }
    
    // Если все еще не найден, используем 0
    id ??= 0;

    return PastureModel(
      id: id,
      coordinates: coordinates,
      name: properties?['name']?.toString() ?? 
            properties?['Name']?.toString() ??
            properties?['NAME']?.toString(),
      properties: properties,
    );
  }

  // Сериализация для сохранения в БД
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'coordinates': coordinates.map((c) => [c.longitude, c.latitude]).toList(),
      'properties': properties,
    };
  }

  // Создание из JSON строки (для БД)
  factory PastureModel.fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    final coordinates = <LatLng>[];
    
    if (json['coordinates'] != null) {
      final coords = json['coordinates'] as List;
      for (var coord in coords) {
        if (coord is List && coord.length >= 2) {
          final lon = (coord[0] as num).toDouble();
          final lat = (coord[1] as num).toDouble();
          final processedCoord = processCoordinate(lon, lat);
          // Проверяем валидность после обработки
          if (isValidWgs84(processedCoord.latitude, processedCoord.longitude)) {
            coordinates.add(processedCoord);
          }
        }
      }
    }

    return PastureModel(
      id: json['id'] as int,
      coordinates: coordinates,
      name: json['name']?.toString(),
      properties: json['properties'] as Map<String, dynamic>?,
    );
  }

  // Сериализация в JSON строку (для БД)
  String toJsonString() {
    return jsonEncode(toJson());
  }
}

