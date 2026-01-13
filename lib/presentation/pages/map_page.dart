import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:kazakhstan_pastures_map/domain/entities/pasture.dart';
import 'package:kazakhstan_pastures_map/presentation/providers/map_providers.dart';
import 'package:kazakhstan_pastures_map/presentation/widgets/map_widget.dart';
import 'package:kazakhstan_pastures_map/presentation/widgets/loading_overlay.dart';
import 'package:kazakhstan_pastures_map/presentation/widgets/status_card.dart';
import 'package:kazakhstan_pastures_map/presentation/widgets/pasture_details_dialog.dart';
import 'package:kazakhstan_pastures_map/presentation/theme/app_theme.dart';

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final MapController _mapController = MapController();
  static const double _minRenderZoom = 6.0;
  int? _selectedPastureId;

  bool _pastureIntersectsBounds(Pasture p, LatLngBounds b) {
    for (final poly in p.coordinates) {
      for (final pt in poly) {
        if (pt.latitude >= b.south &&
            pt.latitude <= b.north &&
            pt.longitude >= b.west &&
            pt.longitude <= b.east) {
          return true;
        }
      }
    }
    return false;
  }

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
      backgroundColor: AppTheme.backgroundColor,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(MediaQuery.of(context).padding.top + kToolbarHeight),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withOpacity(0.2),
                    width: 0.5,
                  ),
                ),
              ),
              child: SafeArea(
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  title: const Text('Карта пастбищ Казахстана'),
              actions: [
          // Кнопка поиска
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.search, size: 22),
              tooltip: 'Поиск пастбищ',
              onPressed: () async {
                final mapState = ref.read(mapNotifierProvider);
                final result = await showSearch<Pasture?>(
                  context: context,
                  delegate: _PastureSearchDelegate(mapState.pastures),
                );
                if (result != null && mounted) {
                  setState(() {
                    _selectedPastureId = result.id;
                  });
                  final b = _computeBounds(result);
                  if (b != null) {
                    _mapController.fitCamera(
                      CameraFit.bounds(
                        bounds: b,
                        padding: const EdgeInsets.all(32),
                        maxZoom: 15,
                      ),
                    );
                  }
                  // Показываем диалог со всеми данными
                  if (mounted) {
                    showDialog(
                      context: context,
                      builder: (context) => PastureDetailsDialog(pasture: result),
                    );
                  }
                }
              },
            ),
          ),
          // Индикатор загрузки или кнопка загрузки
          if (mapState.isDownloading)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.all(12.0),
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                ),
              ),
            )
          else
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.download, size: 22),
                tooltip: 'Загрузить данные',
                onPressed: () {
                  mapNotifier.downloadData();
                },
              ),
            ),
          // Кнопка обновления
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh, size: 22),
              tooltip: 'Обновить',
              onPressed: () {
                mapNotifier.refresh();
              },
            ),
          ),
        ],
                ),
              ),
            ),
          ),
        ),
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
              onPastureTap: (pasture) {
                setState(() {
                  _selectedPastureId = pasture.id;
                });
                // Показываем диалог со всеми данными
                showDialog(
                  context: context,
                  builder: (context) => PastureDetailsDialog(pasture: pasture),
                );
              },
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
        StreamBuilder(
          stream: _mapController.mapEventStream,
          builder: (context, snapshot) {
            double zoom = _minRenderZoom;
            LatLngBounds? bounds;
            try {
              final camera = _mapController.camera;
              zoom = camera.zoom;
              bounds = camera.visibleBounds;
            } catch (_) {
              bounds = null;
            }
            final filtered = (bounds != null && zoom >= _minRenderZoom)
                ? state.pastures.where((p) => _pastureIntersectsBounds(p, bounds!)).toList()
                : <Pasture>[];
            return MapWidget(
              pastures: filtered.isNotEmpty ? filtered : state.pastures,
              mapController: _mapController,
              selectedPastureId: _selectedPastureId,
              currentZoom: zoom,
              onPastureTap: (pasture) {
                setState(() {
                  _selectedPastureId = pasture.id;
                });
                // Показываем диалог со всеми данными
                showDialog(
                  context: context,
                  builder: (context) => PastureDetailsDialog(pasture: pasture),
                );
              },
            );
          },
        ),
        // Верхняя карточка с количеством пастбищ (стеклянный эффект iOS)
        Positioned(
          top: 16,
          left: 16,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Пастбищ: ${state.pastures.length}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        // Нижняя карточка с информацией (стеклянный эффект iOS)
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.grass,
                          color: AppTheme.primaryColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StreamBuilder(
                          stream: _mapController.mapEventStream,
                          builder: (context, snapshot) {
                            double zoom = _minRenderZoom;
                            LatLngBounds? bounds;
                            try {
                              final camera = _mapController.camera;
                              zoom = camera.zoom;
                              bounds = camera.visibleBounds;
                            } catch (_) {
                              bounds = null;
                            }
                            final count = (bounds != null && zoom >= _minRenderZoom)
                                ? state.pastures.where((p) => _pastureIntersectsBounds(p, bounds!)).length
                                : 0;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Найдено пастбищ',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                        fontSize: 12,
                                      ),

                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${count > 0 ? count : state.pastures.length}',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                        fontSize: 18,
                                      ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        
      ],
    );
  }

  LatLngBounds? _computeBounds(Pasture p) {
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLon = double.infinity;
    double maxLon = -double.infinity;
    for (final poly in p.coordinates) {
      for (final c in poly) {
        if (c.latitude < minLat) minLat = c.latitude;
        if (c.latitude > maxLat) maxLat = c.latitude;
        if (c.longitude < minLon) minLon = c.longitude;
        if (c.longitude > maxLon) maxLon = c.longitude;
      }
    }
    if (minLat == double.infinity) return null;
    return LatLngBounds(LatLng(minLat, minLon), LatLng(maxLat, maxLon));
  }
}

class _PastureSearchDelegate extends SearchDelegate<Pasture?> {
  final List<Pasture> pastures;
  _PastureSearchDelegate(this.pastures);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
          },
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  String get searchFieldLabel => 'Поиск пастбищ...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: Theme.of(context).appBarTheme.copyWith(
            backgroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.black.withOpacity(0.05),
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTheme.backgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
      ),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final items = _filtered();
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: AppTheme.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Ничего не найдено',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final p = items[i];
        final title = p.name ??
            p.properties?['name']?.toString() ??
            p.properties?['Name']?.toString() ??
            p.properties?['NUMBER']?.toString() ??
            p.properties?['number']?.toString() ??
            'Пастбище ${p.id}';
        final code = p.properties?['objectid']?.toString() ??
            p.properties?['number']?.toString() ??
            p.id.toString();
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.borderColor.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.grass,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            title: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
            ),
            subtitle: Text(
              'Код: $code',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
            ),
            onTap: () => close(context, p),
          ),
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final items = _filtered();
    if (items.isEmpty && query.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: AppTheme.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Ничего не найдено',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final p = items[i];
        final title = p.name ??
            p.properties?['name']?.toString() ??
            p.properties?['Name']?.toString() ??
            p.properties?['NUMBER']?.toString() ??
            p.properties?['number']?.toString() ??
            'Пастбище ${p.id}';
        final code = p.properties?['objectid']?.toString() ??
            p.properties?['number']?.toString() ??
            p.id.toString();
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.borderColor.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.grass,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            title: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
            ),
            subtitle: Text(
              'Код: $code',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
            ),
            onTap: () => close(context, p),
          ),
        );
      },
    );
  }

  List<Pasture> _filtered() {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return pastures;
    return pastures.where((p) {
      final name = (p.name ??
              p.properties?['name']?.toString() ??
              p.properties?['Name']?.toString() ??
              '')
          .toLowerCase();
      final number = (p.properties?['number']?.toString() ??
              p.properties?['NUMBER']?.toString() ??
              p.properties?['objectid']?.toString() ??
              p.properties?['id']?.toString() ??
              p.id.toString())
          .toLowerCase();
      return name.contains(q) || number.contains(q);
    }).toList();
  }
}
