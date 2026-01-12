

part of 'injection_container.dart';

String _$dioHash() => r'9981490f023f1014de053fc78cd9b7c67103066c';

/// See also [dio].
@ProviderFor(dio)
final dioProvider = AutoDisposeProvider<Dio>.internal(
  dio,
  name: r'dioProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$dioHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')

typedef DioRef = AutoDisposeProviderRef<Dio>;
String _$geoServerRemoteDataSourceHash() =>
    r'299bca45e65b340eb4ad2997d031c4fd0d75856a';

/// See also [geoServerRemoteDataSource].
@ProviderFor(geoServerRemoteDataSource)
final geoServerRemoteDataSourceProvider =
    AutoDisposeProvider<GeoServerRemoteDataSource>.internal(
  geoServerRemoteDataSource,
  name: r'geoServerRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$geoServerRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GeoServerRemoteDataSourceRef
    = AutoDisposeProviderRef<GeoServerRemoteDataSource>;
String _$pastureLocalDataSourceHash() =>
    r'2c3687ff842e5f50bf91ffe2919ace848f24fb5b';

/// See also [pastureLocalDataSource].
@ProviderFor(pastureLocalDataSource)
final pastureLocalDataSourceProvider =
    AutoDisposeProvider<PastureLocalDataSource>.internal(
  pastureLocalDataSource,
  name: r'pastureLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$pastureLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PastureLocalDataSourceRef
    = AutoDisposeProviderRef<PastureLocalDataSource>;
String _$pastureRepositoryHash() => r'31122e7d3fc86d089b850dd06b6b80038f15dc48';

/// See also [pastureRepository].
@ProviderFor(pastureRepository)
final pastureRepositoryProvider =
    AutoDisposeProvider<PastureRepository>.internal(
  pastureRepository,
  name: r'pastureRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$pastureRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PastureRepositoryRef = AutoDisposeProviderRef<PastureRepository>;
String _$getPasturesHash() => r'26969dddbb566c22a4dc77bdf94791fa98f74339';

/// See also [getPastures].
@ProviderFor(getPastures)
final getPasturesProvider = AutoDisposeProvider<GetPastures>.internal(
  getPastures,
  name: r'getPasturesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$getPasturesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetPasturesRef = AutoDisposeProviderRef<GetPastures>;
String _$downloadPastureDataHash() =>
    r'c3da4ddebb5733ddf07ef4eb0cba40a2744bba80';

/// See also [downloadPastureData].
@ProviderFor(downloadPastureData)
final downloadPastureDataProvider =
    AutoDisposeProvider<DownloadPastureData>.internal(
  downloadPastureData,
  name: r'downloadPastureDataProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$downloadPastureDataHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DownloadPastureDataRef = AutoDisposeProviderRef<DownloadPastureData>;
String _$checkOfflineDataHash() => r'2f17327879479df8590695be1e262cc9c8d3e511';

/// See also [checkOfflineData].
@ProviderFor(checkOfflineData)
final checkOfflineDataProvider = AutoDisposeProvider<CheckOfflineData>.internal(
  checkOfflineData,
  name: r'checkOfflineDataProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$checkOfflineDataHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CheckOfflineDataRef = AutoDisposeProviderRef<CheckOfflineData>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
