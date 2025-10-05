class Address {
  final int id;
  final int userId;
  final String title;
  final String address;
  final String? complement;
  final String city;
  final String postalCode;
  final double lat;
  final double lng;
  final bool isDefault;

  Address({
    required this.id,
    required this.userId,
    required this.title,
    required this.address,
    this.complement,
    required this.city,
    required this.postalCode,
    required this.lat,
    required this.lng,
    this.isDefault = false,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      address: json['address'],
      complement: json['complement'],
      city: json['city'],
      postalCode: json['postal_code'],
      lat: json['lat']?.toDouble() ?? 0.0,
      lng: json['lng']?.toDouble() ?? 0.0,
      isDefault: json['is_default'] ?? false,
    );
  }
}
