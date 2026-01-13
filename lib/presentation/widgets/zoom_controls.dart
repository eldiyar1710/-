import 'dart:ui';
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
      required bool isFirst,
      required bool isLast,
    }) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.only(
            topLeft: isFirst ? const Radius.circular(16) : Radius.zero,
            topRight: isFirst ? const Radius.circular(16) : Radius.zero,
            bottomLeft: isLast ? const Radius.circular(16) : Radius.zero,
            bottomRight: isLast ? const Radius.circular(16) : Radius.zero,
          ),
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 20,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      );
    }

    return ClipRRect(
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildButton(
                icon: Icons.add,
                onPressed: () => _onZoom(true),
                isFirst: true,
                isLast: false,
              ),
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: Colors.white.withOpacity(0.3),
              ),
              buildButton(
                icon: Icons.remove,
                onPressed: () => _onZoom(false),
                isFirst: false,
                isLast: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
