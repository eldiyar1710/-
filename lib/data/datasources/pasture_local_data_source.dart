import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:latlong2/latlong.dart';
import 'package:kazakhstan_pastures_map/core/constants/app_constants.dart';
import 'package:kazakhstan_pastures_map/core/errors/failures.dart';
import 'package:kazakhstan_pastures_map/core/utils/result.dart';
import 'package:kazakhstan_pastures_map/data/models/pasture_model.dart';

abstract class PastureLocalDataSource {
  Future<Result<List<PastureModel>>> getPastures();
  Future<Result<void>> savePastures(
    List<PastureModel> pastures, {
    Database? existingDb,
  });
  Future<Result<bool>> hasData();
  Future<Result<void>> loadFromAssets({Database? existingDb});
}

class PastureLocalDataSourceImpl implements PastureLocalDataSource {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);

    final db = await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pastures (
            id INTEGER PRIMARY KEY,
            name TEXT,
            coordinates TEXT,
            properties TEXT
          )
        ''');
        
        // При создании БД пытаемся загрузить данные из assets
        await _loadFromAssetsIfNeeded(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Миграция для версии 2: убеждаемся, что таблица имеет правильную структуру
          // Если таблица уже существует, ничего не делаем
          // В будущем здесь можно добавить миграции данных
        }
      },
    );
    
    // Проверяем, есть ли данные, если нет - загружаем из assets
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) as count FROM pastures')
    ) ?? 0;
    
    if (count == 0) {
      await _loadFromAssetsIfNeeded(db);
    }
    
    return db;
  }

  Future<void> _loadFromAssetsIfNeeded(Database db) async {
    try {
      final result = await loadFromAssets(existingDb: db);
      result.when(
        success: (_) {
          
        },
        error: (failure) {
          
        },
      );
    } catch (e) {
     
    }
  }

  @override
  Future<Result<List<PastureModel>>> getPastures() async {
    try {
      final db = await database;
      final maps = await db.query('pastures', orderBy: 'id ASC');

      final pastures = maps.map((map) {
        try {
          final coordinatesJson = map['coordinates'] as String?;
          final propertiesJson = map['properties'] as String?;
          
          if (coordinatesJson != null && coordinatesJson.isNotEmpty) {
            // Парсим координаты из JSON строки
            final coordsData = jsonDecode(coordinatesJson) as List;
            final coordinates = <LatLng>[];
            for (var coord in coordsData) {
              if (coord is List && coord.length >= 2) {
                final lon = (coord[0] as num).toDouble();
                final lat = (coord[1] as num).toDouble();
                // Используем статический метод из PastureModel для обработки координат
                final processedCoord = PastureModel.processCoordinate(lon, lat);
                // Проверяем валидность после обработки
                if (PastureModel.isValidWgs84(processedCoord.latitude, processedCoord.longitude)) {
                  coordinates.add(processedCoord);
                }
              }
            }

            Map<String, dynamic>? properties;
            if (propertiesJson != null && propertiesJson.isNotEmpty) {
              properties = jsonDecode(propertiesJson) as Map<String, dynamic>?;
            }

            return PastureModel(
              id: map['id'] as int,
              coordinates: coordinates,
              name: map['name']?.toString(),
              properties: properties,
            );
          } else {
            // Fallback для старых данных
            return PastureModel(
              id: map['id'] as int,
              coordinates: const [],
              name: map['name']?.toString(),
            );
          }
        } catch (e) {
          // Если ошибка парсинга, возвращаем базовую модель
          return PastureModel(
            id: map['id'] as int,
            coordinates: const [],
            name: map['name']?.toString(),
          );
        }
      }).toList();

      return Success(pastures);
    } catch (e) {
      return Error(CacheFailure('Ошибка чтения из БД: $e'));
    }
  }

  @override
  Future<Result<void>> savePastures(
    List<PastureModel> pastures, {
    Database? existingDb,
  }) async {
    const maxAttempts = 3;
    int attempt = 0;

    final db = existingDb ?? await database;

    while (true) {
      attempt++;
      try {
        // Используем транзакцию, чтобы избежать конфликтов записи
        await db.transaction((txn) async {
          // Очищаем старые данные
          await txn.delete('pastures');

          final batch = txn.batch();

          for (var pasture in pastures) {
            // Сериализуем координаты в JSON
            final coordinatesJson = jsonEncode(
              pasture.coordinates.map((c) => [c.longitude, c.latitude]).toList(),
            );
            
            // Сериализуем properties в JSON
            final propertiesJson = pasture.properties != null
                ? jsonEncode(pasture.properties)
                : null;

            batch.insert(
              'pastures',
              {
                'id': pasture.id,
                'name': pasture.name,
                'coordinates': coordinatesJson,
                'properties': propertiesJson,
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }

          await batch.commit(noResult: true);
        });

        return const Success(null);
      } catch (e) {
        final message = e.toString();

        // Если база заблокирована, пробуем ещё раз через небольшую паузу
        final shouldRetry = existingDb == null && message.contains('database is locked');
        if (attempt < maxAttempts && shouldRetry) {
          await Future.delayed(const Duration(milliseconds: 200));
          continue;
        }

        return Error(CacheFailure('Ошибка сохранения в БД: $e'));
      }
    }
  }

  @override
  Future<Result<bool>> hasData() async {
    try {
      final db = await database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM pastures');
      final count = Sqflite.firstIntValue(result) ?? 0;
      return Success(count > 0);
    } catch (e) {
      return Error(CacheFailure('Ошибка проверки БД: $e'));
    }
  }

  @override
  Future<Result<void>> loadFromAssets({Database? existingDb}) async {
    try {
      // Пытаемся загрузить данные из assets
      final assetPath = 'assets/data/pastures.json';
      
      String jsonString;
      try {
        jsonString = await rootBundle.loadString(assetPath).timeout(
          const Duration(seconds: 30),
          onTimeout: () => throw TimeoutException('Таймаут загрузки файла из assets'),
        );
      } catch (e) {
        // Файл не найден в assets - это нормально, значит данные нужно загрузить с сервера
        return Error(CacheFailure('Файл с данными не найден в assets: $e'));
      }

      if (jsonString.isEmpty) {
        return const Error(CacheFailure('Файл assets пустой'));
      }

      // Парсим GeoJSON с таймаутом
      Map<String, dynamic> jsonData;
      try {
        jsonData = await Future(() {
          return jsonDecode(jsonString) as Map<String, dynamic>;
        }).timeout(
          const Duration(minutes: 2),
          onTimeout: () => throw TimeoutException('Таймаут парсинга JSON'),
        );
      } catch (e) {
        return Error(CacheFailure('Ошибка парсинга JSON: $e'));
      }
      
      final features = jsonData['features'] as List?;

      if (features == null || features.isEmpty) {
        return const Error(CacheFailure('Нет данных в файле assets'));
      }

      // Конвертируем в PastureModel с периодическими паузами для UI
      final pastures = <PastureModel>[];
      int featureIndex = 0;
      int successCount = 0;
      int errorCount = 0;
      const int batchSize = 100; // Обрабатываем по 100 features за раз

      for (int i = 0; i < features.length; i++) {
        try {
          final feature = features[i];
          if (feature is Map<String, dynamic>) {
            // Создаем копию feature для безопасной модификации
            final featureMap = Map<String, dynamic>.from(feature);
            
            // Если нет id в properties, используем индекс
            final properties = featureMap['properties'] as Map<String, dynamic>?;
            if (properties == null || properties.isEmpty || !properties.containsKey('id')) {
              // Устанавливаем id напрямую в feature, если его нет
              if (featureMap['id'] == null) {
                featureMap['id'] = featureIndex + 1;
              }
            }

            final pasture = PastureModel.fromJson(featureMap);
            if (pasture.coordinates.isNotEmpty) {
              pastures.add(pasture);
              successCount++;
            }
          }
          featureIndex++;
          
          // Периодически даем UI возможность обновиться
          if (i % batchSize == 0 && i > 0) {
            await Future.delayed(const Duration(milliseconds: 1));
          }
        } catch (e) {
          // Пропускаем некорректные features
          errorCount++;
          continue;
        }
      }

      if (pastures.isEmpty) {
        return Error(CacheFailure('Не удалось распарсить данные из assets. Успешно: $successCount, Ошибок: $errorCount'));
      }

      // Сохраняем в БД
      final saveResult = await savePastures(
        pastures,
        existingDb: existingDb,
      );
      return saveResult.when(
        success: (_) => const Success(null),
        error: (failure) => Error(failure),
      );
    } on TimeoutException catch (e) {
      return Error(CacheFailure('Таймаут при загрузке из assets: $e'));
    } catch (e, stackTrace) {
      return Error(CacheFailure('Ошибка загрузки из assets: $e'));
    }
  }
}

