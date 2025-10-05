import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/users.dart';

class AuthService {
  final String baseUrl = "http://127.0.0.1:8000/api/v1/";

  // Inscription Client
  Future<User> registerClient({
    required String name,
    required String password,
    String? email,
    String? phone,
  }) async {
    print('🔄 [AuthService] Appel API: $baseUrl/auth/register/client');
    print(
      '📦 [AuthService] Données envoyées: {name: $name, email: $email, phone: $phone}',
    );

    final response = await http.post(
      Uri.parse('$baseUrl/auth/register/client'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'password': password,
        'password_confirmation': password,
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      }),
    );

    print('📡 [AuthService] Statut HTTP: ${response.statusCode}');
    print('📄 [AuthService] Corps de la réponse: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = jsonDecode(response.body);
      print('✅ [AuthService] Inscription réussie: ${responseData['user']}');
      return User.fromJson(responseData['user']);
    } else {
      final errorData = jsonDecode(response.body);
      final errorMessage =
          errorData['message'] ?? 'Erreur d\'inscription client';
      print('❌ [AuthService] Erreur API: $errorMessage');
      print('🔍 [AuthService] Détails erreur: $errorData');
      throw Exception(errorMessage);
    }
  }

  // ... autres méthodes

  // Inscription Restaurant
  Future<User> registerRestaurant({
    required String name,
    required String password,
    String? email,
    String? phone,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register/restaurant'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'password': password,
        'password_confirmation': password,
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = jsonDecode(response.body);
      return User.fromJson(responseData['user']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
        errorData['message'] ?? 'Erreur d\'inscription restaurant',
      );
    }
  }

  // Connexion (utilise votre route /auth/client/login)
  Future<User> login({
    required String login, // Peut être email ou phone
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/client/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'login': login, 'password': password}),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return User.fromJson(responseData['user']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Erreur de connexion');
    }
  }

  // Envoyer le code SMS (pour vérification)
  Future<void> sendSmsCode(String phone) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/client/send-code'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone}),
    );

    if (response.statusCode != 200) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Erreur d\'envoi du code SMS');
    }
  }

  // Vérifier le code SMS
  Future<User> verifySmsCode(String phone, String code) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/client/verify-code'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'code': code}),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return User.fromJson(responseData['user']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Code SMS invalide');
    }
  }
}
