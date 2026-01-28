// lib/services/auth_api_service.dart
import 'dart:io';
import 'api_service.dart';
import '../models/auth_response_model.dart';
import '../models/image_verification_model.dart';

class AuthApiService {
  /// Login de usuario
  static Future<ApiResponse<AuthResponse>> login({
    required String usuario,
    required String contrasena,
  }) async {
    return await ApiService.request<AuthResponse>(
      endpoint: 'auth/login',
      method: 'POST',
      body: {
        'correo': usuario,
        'password': contrasena,
      },
      fromJson: (json) => AuthResponse.fromJson(json),
    );
  }

  /// Registro de nuevo usuario
  static Future<ApiResponse<AuthResponse>> register({
    required String usuario,
    required String contrasena,
    required String nombres,
    required String apellidos,
    required int edad,
    required String sexo,
  }) async {
    return await ApiService.request<AuthResponse>(
      endpoint: 'auth/register',
      method: 'POST',
      body: {
        'usuario': usuario,
        'password': contrasena,
        'nombres': nombres,
        'apellidos': apellidos,
        'edad': edad,
        'sexo': sexo,
      },
      fromJson: (json) => AuthResponse.fromJson(json),
    );
  }

  /// Validar token actual
  static Future<ApiResponse<dynamic>> validateToken(String token) async {
    return await ApiService.request(
      endpoint: 'auth/validate',
      method: 'GET',
      token: token,
    );
  }

  /// Refresh token
  static Future<ApiResponse<AuthResponse>> refreshToken(String token) async {
    return await ApiService.request<AuthResponse>(
      endpoint: 'auth/refresh',
      method: 'POST',
      token: token,
      fromJson: (json) => AuthResponse.fromJson(json),
    );
  }

  /// Recuperar contraseña
  static Future<ApiResponse<dynamic>> forgotPassword({
    required String usuario,
  }) async {
    return await ApiService.request(
      endpoint: 'auth/forgot-password',
      method: 'POST',
      body: {
        'usuario': usuario,
      },
    );
  }

  /// Reset contraseña
  static Future<ApiResponse<dynamic>> resetPassword({
    required String token,
    required String nuevaContrasena,
  }) async {
    return await ApiService.request(
      endpoint: 'auth/reset-password',
      method: 'POST',
      body: {
        'token': token,
        'nueva_contrasena': nuevaContrasena,
      },
    );
  }

  /// Logout
  static Future<ApiResponse<dynamic>> logout(String token) async {
    return await ApiService.request(
      endpoint: 'auth/logout',
      method: 'POST',
      token: token,
    );
  }

  /// Verificar imagen para detectar rostro
  /// Envía la imagen como FormData con el campo 'fotoPerfil'
  static Future<ApiResponse<ImageVerificationResponse>> verificarImagen({
    required File imagenPath,
  }) async {
    return await ApiService.multipartRequest<ImageVerificationResponse>(
      endpoint: 'auth/verificar-imagen',
      method: 'POST',
      files: {
        'fotoPerfil': imagenPath,
      },
      fromJson: (json) => ImageVerificationResponse.fromJson(json),
    );
  }

  /// Registro de nuevo usuario con imagen (multipart/formdata)
  static Future<ApiResponse<AuthResponse>> registerWithImage({
    required String usuario,
    required String contrasena,
    required String nombres,
    required String apellidos,
    required int edad,
    required String sexo,
    required File fotoPerfil,
  }) async {
    // Enviar como multipart form-data con campos individuales
    // El backend recibe: correo, password, nombres, apellidos, edad (string), sexo, fotoPerfil (file)
    return await ApiService.multipartRequest<AuthResponse>(
      endpoint: 'auth/register',
      method: 'POST',
      fields: {
        'correo': usuario,
        'password': contrasena,
        'nombres': nombres,
        'apellidos': apellidos,
        'edad': edad, // Se convierte a "23" en el multipart
        'sexo': sexo,
      },
      files: {
        'fotoPerfil': fotoPerfil,
      },
      fromJson: (json) => AuthResponse.fromJson(json),
    );
  }
}
