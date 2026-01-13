import 'package:dio/dio.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:kazakhstan_pastures_map/data/datasources/geoserver_remote_data_source.dart';
import 'package:kazakhstan_pastures_map/data/datasources/pasture_local_data_source.dart';
import 'package:kazakhstan_pastures_map/data/repositories/pasture_repository_impl.dart';
import 'package:kazakhstan_pastures_map/domain/repositories/pasture_repository.dart';
import 'package:kazakhstan_pastures_map/domain/usecases/get_pastures.dart';
import 'package:kazakhstan_pastures_map/domain/usecases/download_pasture_data.dart';
import 'package:kazakhstan_pastures_map/domain/usecases/check_offline_data.dart';

part 'injection_container.g.dart';

// Dio Provider
@riverpod
Dio dio(Ref ref) {
  final dio = Dio();
  
  
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 60);
  dio.options.sendTimeout = const Duration(seconds: 30);
  
 
  dio.options.validateStatus = (status) => status != null && status < 500;
  
  return dio;
}


@riverpod
GeoServerRemoteDataSource geoServerRemoteDataSource(Ref ref) {
  return GeoServerRemoteDataSourceImpl(ref.watch(dioProvider));
}

@riverpod
PastureLocalDataSource pastureLocalDataSource(Ref ref) {
  return PastureLocalDataSourceImpl();
}

// Repository
@riverpod
PastureRepository pastureRepository(Ref ref) {
  return PastureRepositoryImpl(
    remoteDataSource: ref.watch(geoServerRemoteDataSourceProvider),
    localDataSource: ref.watch(pastureLocalDataSourceProvider),
  );
}


@riverpod
GetPastures getPastures(Ref ref) {
  return GetPastures(ref.watch(pastureRepositoryProvider));
}

@riverpod
DownloadPastureData downloadPastureData(Ref ref) {
  return DownloadPastureData(ref.watch(pastureRepositoryProvider));
}

@riverpod
CheckOfflineData checkOfflineData(Ref ref) {
  return CheckOfflineData(ref.watch(pastureRepositoryProvider));
}
