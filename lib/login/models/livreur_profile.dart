// Provisoire

class LivreurProfile {
  final int id;
  final int userId;
  final bool isAvailable;
  final double? currentLat;
  final double? currentLng;
  final String? vehicleType;
  final String? licensePlate;
  final double rating;
  final int totalDeliveries;

  LivreurProfile({
    required this.id,
    required this.userId,
    required this.isAvailable,
    this.currentLat,
    this.currentLng,
    this.vehicleType,
    this.licensePlate,
    this.rating = 0.0,
    this.totalDeliveries = 0,
  });

  factory LivreurProfile.fromJson(Map<String, dynamic> json) {
    return LivreurProfile(
      id: json['id'],
      userId: json['user_id'],
      isAvailable: json['is_available'] ?? false,
      currentLat: json['current_lat']?.toDouble(),
      currentLng: json['current_lng']?.toDouble(),
      vehicleType: json['vehicle_type'],
      licensePlate: json['license_plate'],
      rating: json['rating']?.toDouble() ?? 0.0,
      totalDeliveries: json['total_deliveries'] ?? 0,
    );
  }
}
