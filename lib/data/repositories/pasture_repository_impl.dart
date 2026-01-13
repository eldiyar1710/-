import 'dart:convert';
import 'package:flutter/services.dart';

import 'package:kazakhstan_pastures_map/core/errors/failures.dart';
import 'package:kazakhstan_pastures_map/core/utils/result.dart';
import 'package:kazakhstan_pastures_map/domain/entities/pasture.dart';
import 'package:kazakhstan_pastures_map/domain/repositories/pasture_repository.dart';
import 'package:kazakhstan_pastures_map/data/datasources/geoserver_remote_data_source.dart';
import 'package:kazakhstan_pastures_map/data/datasources/pasture_local_data_source.dart';
import 'package:kazakhstan_pastures_map/data/models/pasture_model.dart';

class PastureRepositoryImpl implements PastureRepository {
  final GeoServerRemoteDataSource remoteDataSource;
  final PastureLocalDataSource localDataSource;

  PastureRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Result<List<Pasture>>> getPastures() async {
    // 1. Пытаемся прочитать данные из локальной БД
    final localResult = await localDataSource.getPastures();

    return localResult.when(
      success: (pastures) async {
        // Если данные есть - просто возвращаем их
        if (pastures.isNotEmpty) {
          return Success<List<Pasture>>(pastures);
        }

        // Если данных нет, пробуем загрузить из assets и прочитать ещё раз
        return await _loadFromAssetsAndGet();
      },
      // Если при чтении из БД ошибка - тоже пробуем восстановиться из assets
      error: (_) async => await _loadFromAssetsAndGet(),
    );
  }

  /// Загружает данные из assets в БД и возвращает их
  Future<Result<List<Pasture>>> _loadFromAssetsAndGet() async {
    final loadResult = await localDataSource.loadFromAssets();

    return loadResult.when(
      success: (_) async {
        final afterLoad = await localDataSource.getPastures();
        return afterLoad.when(
          success: (pastures) => Success<List<Pasture>>(pastures),
          error: (failure) => Error(failure),
        );
      },
      error: (failure) async {
        // Если БД заблокирована или сохранить не удалось, пробуем прочитать данные
        // напрямую из assets, минуя БД.
        if (failure.message.contains('database is locked')) {
          return await _readFromAssetsDirectly();
        }
        return Error(failure);
      },
    );
  }

  /// Чтение данных напрямую из assets без использования БД.
  Future<Result<List<Pasture>>> _readFromAssetsDirectly() async {
    try {
      const assetPath = 'assets/data/pastures.json';

      final jsonString = await rootBundle.loadString(assetPath);
      if (jsonString.isEmpty) {
        return const Error(CacheFailure('Файл assets пустой'));
      }

      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      final features = jsonData['features'] as List?;

      if (features == null || features.isEmpty) {
        return const Error(CacheFailure('Нет данных в файле assets'));
      }

      final pastures = <PastureModel>[];
      int featureIndex = 0;

      for (var feature in features) {
        try {
          if (feature is Map<String, dynamic>) {
            final featureMap = Map<String, dynamic>.from(feature);

            final properties = featureMap['properties'] as Map<String, dynamic>?;
            if (properties == null || properties.isEmpty || !properties.containsKey('id')) {
              if (featureMap['id'] == null) {
                featureMap['id'] = featureIndex + 1;
              }
            }

            final pasture = PastureModel.fromJson(featureMap);
            if (pasture.coordinates.isNotEmpty) {
              pastures.add(pasture);
            }
          }
          featureIndex++;
        } catch (_) {
          // Пропускаем некорректные features
          continue;
        }
      }

      if (pastures.isEmpty) {
        return const Error(CacheFailure('Не удалось распарсить данные из assets'));
      }

      // Возвращаем как доменные сущности
      return Success<List<Pasture>>(pastures);
    } catch (e) {
      return Error(CacheFailure('Ошибка чтения из assets: $e'));
    }
  }

  @override
  Future<Result<void>> downloadPastureData() async {
    final remoteResult = await remoteDataSource.getPastures();
    
    return remoteResult.when(
      success: (pastures) async {
        final saveResult = await localDataSource.savePastures(pastures);
        return saveResult.when(
          success: (_) => const Success(null),
          error: (failure) => Error(failure),
        );
      },
      error: (failure) => Error(failure),
    );
  }

  @override
  Future<Result<bool>> checkOfflineData() async {
    final hasDataResult = await localDataSource.hasData();
    
    return hasDataResult.when(
      success: (hasData) async {
        if (!hasData) {
          // Если данных нет в БД, пытаемся загрузить из assets
          final loadResult = await localDataSource.loadFromAssets();
          return loadResult.when(
            success: (_) {
              // Данные успешно загружены из assets
              return const Success(true);
            },
            error: (failure) {
              // Не удалось загрузить из assets, возвращаем false
              return const Success(false);
            },
          );
        }
        return Success(hasData);
      },
      error: (failure) => Error(failure),
    );
  }
}
