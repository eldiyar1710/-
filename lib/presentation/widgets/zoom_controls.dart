import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

class ZoomControls extends StatelessWidget {
  final MapController mapController;
  final double minZoom;
  final double maxZoom;
  final double step;

  const ZoomControls({
    super.key,
    required this.mapController,
    this.minZoom = 4.0,
    this.maxZoom = 18.0,
    this.step = 0.5,
  });

  void _onZoom(bool zoomIn) {
    try {
      final camera = mapController.camera;
      final currentZoom = camera.zoom;
      final targetZoom = (zoomIn ? currentZoom + step : currentZoom - step)
          .clamp(minZoom, maxZoom);

      if (targetZoom == currentZoom) return;
      mapController.move(camera.center, targetZoom);
    } catch (_) {
      // MapController ещё не привязан к виджету — игнорируем нажатие.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget buildButton({
      required IconData icon,
      required VoidCallback onPressed,
    }) {
      return SizedBox(
        width: 44,
        height: 44,
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, size: 22),
          splashRadius: 28,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              offset: Offset(0, 4),
              blurRadius: 10,
            ),
          ],
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withOpacity(0.3),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildButton(
              icon: Icons.add,
              onPressed: () => _onZoom(true),
            ),
            const Divider(height: 1, thickness: 1),
            buildButton(
              icon: Icons.remove,
              onPressed: () => _onZoom(false),
            ),
          ],
        ),
      ),
    );
  }
}

