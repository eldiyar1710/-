import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import '../providers/map_providers.dart';
import '../widgets/map_widget.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/status_card.dart';
import '../theme/app_theme.dart';

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Проверяем офлайн данные после первого рендера
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Небольшая задержка для инициализации БД
      await Future.delayed(const Duration(milliseconds: 100));
      ref.read(mapNotifierProvider.notifier).checkOffline();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapNotifierProvider);
    final mapNotifier = ref.read(mapNotifierProvider.notifier);

    // Слушаем изменения состояния для показа ошибок
    ref.listen<MapState>(mapNotifierProvider, (previous, next) {
      if (next.errorMessage != null && previous?.errorMessage != next.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта пастбищ Казахстана'),
        actions: [
          if (mapState.isDownloading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Загрузить данные',
              onPressed: () {
                mapNotifier.downloadData();
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить',
            onPressed: () {
              mapNotifier.refresh();
            },
          ),
        ],
      ),
      body: _buildBody(mapState, mapNotifier),
    );
  }

  Widget _buildBody(MapState state, MapNotifier notifier) {
    if (state.isLoading && state.pastures.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (state.isDownloading) {
      return Stack(
        children: [
          if (state.pastures.isNotEmpty)
            MapWidget(
              pastures: state.pastures,
              mapController: _mapController,
            )
          else
            const Center(child: CircularProgressIndicator()),
          const LoadingOverlay(
            message: 'Загрузка данных с сервера...',
          ),
        ],
      );
    }

    if (state.hasNoData) {
      return Center(
        child: StatusCard(
          message: 'Нет офлайн данных. Загрузите данные для работы без интернета.',
          icon: Icons.cloud_download,
          actionLabel: 'Загрузить',
          onAction: () {
            notifier.downloadData();
          },
        ),
      );
    }

    if (state.errorMessage != null && state.pastures.isEmpty) {
      return Center(
        child: StatusCard(
          message: state.errorMessage!,
          icon: Icons.error_outline,
          color: AppTheme.errorColor,
          actionLabel: 'Повторить',
          onAction: () {
            notifier.checkOffline();
          },
        ),
      );
    }

    if (state.pastures.isEmpty) {
      return Center(
        child: StatusCard(
          message: 'Пастбища не найдены',
          icon: Icons.info_outline,
          actionLabel: 'Обновить',
          onAction: () {
            notifier.refresh();
          },
        ),
      );
    }

    return Stack(
      children: [
        MapWidget(
          pastures: state.pastures,
          mapController: _mapController,
        ),
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Icon(
                    Icons.grass,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Найдено пастбищ: ${state.pastures.length}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

