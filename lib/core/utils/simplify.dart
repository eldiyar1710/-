import 'package:latlong2/latlong.dart';

double _perpendicularDistance(LatLng p, LatLng start, LatLng end) {
  final x0 = p.longitude;
  final y0 = p.latitude;
  final x1 = start.longitude;
  final y1 = start.latitude;
  final x2 = end.longitude;
  final y2 = end.latitude;

  final dx = x2 - x1;
  final dy = y2 - y1;
  if (dx == 0 && dy == 0) {
    final ddx = x0 - x1;
    final ddy = y0 - y1;
    return (ddx * ddx + ddy * ddy).abs();
  }

  final t = ((x0 - x1) * dx + (y0 - y1) * dy) / (dx * dx + dy * dy);
  final xt = x1 + t * dx;
  final yt = y1 + t * dy;
  final ddx = x0 - xt;
  final ddy = y0 - yt;
  return (ddx * ddx + ddy * ddy).abs();
}

List<LatLng> simplifyDouglasPeucker(List<LatLng> points, double epsilon) {
  if (points.length <= 2) return points;
  final first = points.first;
  final last = points.last;

  double dmax = 0.0;
  int index = 0;
  for (int i = 1; i < points.length - 1; i++) {
    final d = _perpendicularDistance(points[i], first, last);
    if (d > dmax) {
      index = i;
      dmax = d;
    }
  }

  if (dmax > (epsilon * epsilon)) {
    final rec1 = simplifyDouglasPeucker(points.sublist(0, index + 1), epsilon);
    final rec2 = simplifyDouglasPeucker(points.sublist(index, points.length), epsilon);
    return [
      ...rec1.sublist(0, rec1.length - 1),
      ...rec2,
    ];
  } else {
    return [first, last];
  }
}

