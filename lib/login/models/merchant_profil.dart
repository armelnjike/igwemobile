class MerchantProfile {
  final int id;

  MerchantProfile({required this.id});

  factory MerchantProfile.fromJson(Map<String, dynamic> json) {
    return MerchantProfile(id: json['id']);
  }
}
