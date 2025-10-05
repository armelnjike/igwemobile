import 'livreur_profile.dart';
import 'address.dart';
import 'merchant_profil.dart';

class User {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String role;
  final String status;
  final bool isVerified;
  final bool isActive;
  final bool isSuperAdmin;
  final DateTime? emailVerifiedAt;
  final DateTime? phoneVerifiedAt;
  final DateTime? lastLoginAt;
  final String? profileImage;
  final String? address;
  final List<String>? permissions;
  final int failedLoginAttempts;
  final DateTime? lockedUntil;

  // Relations (optionnelles - à charger si besoin)
  final LivreurProfile? livreurProfile;
  final MerchantProfile? merchantProfile;
  final List<Address>? addresses;

  User({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.role,
    required this.status,
    required this.isVerified,
    required this.isActive,
    required this.isSuperAdmin,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    this.lastLoginAt,
    this.profileImage,
    this.address,
    this.permissions,
    this.failedLoginAttempts = 0,
    this.lockedUntil,
    this.livreurProfile,
    this.merchantProfile,
    this.addresses,
  });

  // Factory pour créer un User depuis le JSON Laravel
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      role: json['role'] ?? 'client',
      status: json['status'] ?? 'pending',
      isVerified: json['is_verified'] ?? false,
      isActive: json['is_active'] ?? true,
      isSuperAdmin: json['is_super_admin'] ?? false,
      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.parse(json['email_verified_at'])
          : null,
      phoneVerifiedAt: json['phone_verified_at'] != null
          ? DateTime.parse(json['phone_verified_at'])
          : null,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'])
          : null,
      profileImage: json['profile_image'],
      address: json['address'],
      permissions: json['permissions'] != null
          ? List<String>.from(json['permissions'])
          : null,
      failedLoginAttempts: json['failed_login_attempts'] ?? 0,
      lockedUntil: json['locked_until'] != null
          ? DateTime.parse(json['locked_until'])
          : null,
      // Charger les relations si incluses dans la réponse
      livreurProfile: json['livreur_profile'] != null
          ? LivreurProfile.fromJson(json['livreur_profile'])
          : null,
      merchantProfile: json['merchant_profile'] != null
          ? MerchantProfile.fromJson(json['merchant_profile'])
          : null,
      addresses: json['addresses'] != null
          ? (json['addresses'] as List).map((a) => Address.fromJson(a)).toList()
          : null,
    );
  }

  // Convertir en JSON pour l'envoi à l'API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'is_verified': isVerified,
      'is_active': isActive,
      'is_super_admin': isSuperAdmin,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'phone_verified_at': phoneVerifiedAt?.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
      'profile_image': profileImage,
      'address': address,
      'permissions': permissions,
      'failed_login_attempts': failedLoginAttempts,
      'locked_until': lockedUntil?.toIso8601String(),
    };
  }

  // ====================== MÉTHODES UTILITAIRES ======================

  // Vérifier les rôles
  bool get isClient => role == 'client';
  bool get isLivreur => role == 'livreur';
  bool get isRestaurant => role == 'restaurant';
  bool get isAdmin => role == 'admin';

  // Vérifier le statut
  bool get isPending => status == 'pending';
  bool get isActiveStatus => status == 'active';
  bool get isInactive => status == 'inactive';
  bool get isBanned => status == 'banned';

  // Vérifications de sécurité
  bool get canLogin => isActive && isActiveStatus && !isBanned;
  bool get isPhoneVerified => phoneVerifiedAt != null;
  bool get isEmailVerified => emailVerifiedAt != null;
  bool get isFullyVerified => isPhoneVerified && isEmailVerified;

  // URL de l'avatar (comme dans votre Laravel)
  String get avatarUrl {
    if (profileImage != null && profileImage!.isNotEmpty) {
      return 'https://votre-domaine.com/storage/$profileImage';
    }
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=0D8ABC&color=fff';
  }

  // Vérifier les permissions
  bool hasPermission(String permission) {
    return isSuperAdmin || (permissions?.contains(permission) ?? false);
  }

  // Vérifier si le compte est verrouillé
  bool get isLocked {
    if (lockedUntil == null) return false;
    return lockedUntil!.isAfter(DateTime.now());
  }

  // Nom d'affichage avec rôle
  String get displayNameWithRole {
    String roleText = '';
    switch (role) {
      case 'client':
        roleText = 'Client';
        break;
      case 'livreur':
        roleText = 'Livreur';
        break;
      case 'restaurant':
        roleText = 'Restaurant';
        break;
      case 'admin':
        roleText = 'Administrateur';
        break;
    }
    return '$name ($roleText)';
  }
}
