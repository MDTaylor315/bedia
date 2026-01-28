// lib/models/auth_response.dart
import 'package:intruder_alert/models/user_model.dart';

class AuthResponse {
  final String accessToken;
  final Usuario usuario;

  AuthResponse({
    required this.accessToken,
    required this.usuario,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] ?? '',
      usuario: Usuario.fromJson(json['usuario'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'usuario': usuario.toJson(),
    };
  }
}
