import 'package:dio/dio.dart';
import 'package:kazakhstan_pastures_map/core/constants/app_constants.dart';
import 'package:kazakhstan_pastures_map/core/errors/failures.dart';
import 'package:kazakhstan_pastures_map/core/utils/result.dart';
import 'package:kazakhstan_pastures_map/data/models/pasture_model.dart';

abstract class GeoServerRemoteDataSource {
  Future<Result<List<PastureModel>>> getPastures();
}

class GeoServerRemoteDataSourceImpl implements GeoServerRemoteDataSource {
  final Dio dio;

  GeoServerRemoteDataSourceImpl(this.dio);

  @override
  Future<Result<List<PastureModel>>> getPastures() async {
    try {
      
      final url = '${AppConstants.geoserverBaseUrl}/${AppConstants.workspace}/ows'
          '?service=WFS'
          '&version=1.0.0'
          '&request=GetFeature'
          '&typeName=${AppConstants.workspace}:${AppConstants.pastureLayer}'
          '&outputFormat=application/json'
          '&srsName=EPSG:4326'
          '&maxFeatures=10000';

      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        
       
        if (data is! Map<String, dynamic>) {
          return const Error(ServerFailure('Некорректный формат ответа сервера'));
        }

        final features = data['features'] as List?;
        
        if (features == null || features.isEmpty) {
          return const Error(ServerFailure('Нет данных на сервере'));
        }

        final pastures = <PastureModel>[];
        int featureIndex = 0;
        
        for (var feature in features) {
          try {
            if (feature is Map<String, dynamic>) {
              
              if (feature['properties'] == null || 
                  (feature['properties'] as Map).isEmpty ||
                  !(feature['properties'] as Map).containsKey('id')) {
                feature['id'] = featureIndex + 1;
              }
              
              final pasture = PastureModel.fromJson(feature);
              if (pasture.coordinates.isNotEmpty) {
                pastures.add(pasture);
              }
            }
            featureIndex++;
          } catch (e) {
            
            continue;
          }
        }

        if (pastures.isEmpty) {
          return const Error(ServerFailure('Не удалось распарсить данные с сервера'));
        }

        return Success(pastures);
      } else {
        return Error(ServerFailure('Ошибка сервера: ${response.statusCode}'));
      }
    } catch (e) {
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          return const Error(NetworkFailure('Превышено время ожидания ответа от сервера'));
        }
        if (e.type == DioExceptionType.connectionError) {
          return const Error(NetworkFailure('Ошибка подключения к серверу'));
        }
        return Error(NetworkFailure('Ошибка сети: ${e.message ?? "Неизвестная ошибка"}'));
      }
      return Error(ServerFailure('Неизвестная ошибка: $e'));
    }
  }
}

