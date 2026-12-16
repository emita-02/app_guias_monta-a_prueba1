class FallEvent {
  const FallEvent({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.acceleration,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final double? latitude;
  final double? longitude;
  final double acceleration;
  final String status;
  final DateTime createdAt;

  factory FallEvent.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final acceleration = json['acceleration'];
    final status = json['status'];
    final createdAt = json['created_at'];
    if (id is! num ||
        acceleration is! num ||
        status is! String ||
        createdAt is! String) {
      throw const FormatException('Invalid fall event data.');
    }

    final latitude = json['latitude'];
    final longitude = json['longitude'];
    return FallEvent(
      id: id.toInt(),
      latitude: latitude is num ? latitude.toDouble() : null,
      longitude: longitude is num ? longitude.toDouble() : null,
      acceleration: acceleration.toDouble(),
      status: status,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
