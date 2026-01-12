import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/pasture.dart';
import '../../domain/usecases/get_pastures.dart';
import '../../domain/usecases/download_pasture_data.dart';
import '../../domain/usecases/check_offline_data.dart';
import '../../core/utils/result.dart';
import '../../core/di/injection_container.dart';

// State классы
class MapState extends Equatable {
  final List<Pasture> pastures;
  final bool isLoading;
  final bool isDownloading;
  final String? errorMessage;
  final bool hasNoData;

  const MapState({
    this.pastures = const [],
    this.isLoading = false,
    this.isDownloading = false,
    this.errorMessage,
    this.hasNoData = false,
  });

  MapState copyWith({
    List<Pasture>? pastures,
    bool? isLoading,
    bool? isDownloading,
    String? errorMessage,
    bool? hasNoData,
    bool clearError = false,
  }) {
    return MapState(
      pastures: pastures ?? this.pastures,
      isLoading: isLoading ?? this.isLoading,
      isDownloading: isDownloading ?? this.isDownloading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasNoData: hasNoData ?? this.hasNoData,
    );
  }

  @override
  List<Object?> get props => [pastures, isLoading, isDownloading, errorMessage, hasNoData];
}

// StateNotifier для управления состоянием карты
class MapNotifier extends StateNotifier<MapState> {
  final GetPastures getPastures;
  final DownloadPastureData downloadPastureData;
  final CheckOfflineData checkOfflineData;

  MapNotifier({
    required this.getPastures,
    required this.downloadPastureData,
    required this.checkOfflineData,
  }) : super(const MapState());

  Future<void> loadPastures() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await getPastures();
    result.when(
      success: (pastures) {
        state = state.copyWith(
          pastures: pastures,
          isLoading: false,
          hasNoData: false,
        );
      },
      error: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
    );
  }

  Future<void> downloadData() async {
    state = state.copyWith(isDownloading: true, clearError: true);

    final result = await downloadPastureData();
    result.when(
      success: (_) {
        state = state.copyWith(isDownloading: false);
        // После загрузки обновляем данные
        loadPastures();
      },
      error: (failure) {
        state = state.copyWith(
          isDownloading: false,
          errorMessage: failure.message,
        );
      },
    );
  }

  /// Упрощённая логика: просто пытаемся загрузить пастбища.
  /// Внутри репозитория при необходимости данные сами подтянутся из assets.
  Future<void> checkOffline() async {
    await loadPastures();
  }

  void refresh() {
    loadPastures();
  }
}

// Главный provider для MapNotifier
final mapNotifierProvider = StateNotifierProvider<MapNotifier, MapState>((ref) {
  return MapNotifier(
    getPastures: ref.watch(getPasturesProvider),
    downloadPastureData: ref.watch(downloadPastureDataProvider),
    checkOfflineData: ref.watch(checkOfflineDataProvider),
  );
});

