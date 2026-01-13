import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;

class CachingTileProvider extends TileProvider {
  final String cacheDir;
  CachingTileProvider(this.cacheDir);

  @override
  ImageProvider<Object> getImage(TileCoordinates coordinates, TileLayer options) {
    final path = '$cacheDir/${coordinates.z}_${coordinates.x}_${coordinates.y}.png';
    final file = File(path);
    if (file.existsSync()) {
      return FileImage(file);
    }
    final url = _buildUrl(options, coordinates);
    _save(url, file);
    return NetworkImage(url);
  }

  String _buildUrl(TileLayer options, TileCoordinates c) {
    final template = options.urlTemplate ?? '';
    var url = template
        .replaceAll('{z}', '${c.z}')
        .replaceAll('{x}', '${c.x}')
        .replaceAll('{y}', '${c.y}');
    if (options.subdomains.isNotEmpty && url.contains('{s}')) {
      final subs = options.subdomains;
      final idx = ((c.x + c.y + c.z) % subs.length).abs();
      url = url.replaceAll('{s}', subs[idx]);
    }
    return url;
  }

  void _save(String url, File file) {
    Future(() async {
      try {
        final res = await http.get(Uri.parse(url));
        if (res.statusCode == 200) {
          await file.create(recursive: true);
          await file.writeAsBytes(res.bodyBytes);
        }
      } catch (_) {}
    });
  }
}
