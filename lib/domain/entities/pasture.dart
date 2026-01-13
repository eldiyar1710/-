import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class Pasture extends Equatable {
  final int id;
  final List<List<LatLng>> coordinates;
  final String? name;
  final Map<String, dynamic>? properties;

  const Pasture({
    required this.id,
    required this.coordinates,
    this.name,
    this.properties,
  });

  @override
  List<Object?> get props => [id, coordinates, name, properties];
}

