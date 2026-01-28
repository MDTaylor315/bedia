// lib/providers/auth_provider.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intruder_alert/models/user_model.dart';
import '../models/auth_response_model.dart';
import '../services/auth_api_service.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  static const String _keyAccessToken = 'access_token';
  static const String _keyUserData = 'user_data';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? _accessToken;
  Usuario? _usuario;
  bool _isLoading = true;

  // Getters
  String? get accessToken => _accessToken;
  Usuario? get usuario => _usuario;
  bool get isAuthenticated => _accessToken != null && _usuario != null;
  bool get isLoading => _isLoading;

  /// Inicializa el provider cargando datos del storage
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadFromStorage();
    } catch (e) {
      debugPrint('Error inicializando AuthProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carga los datos guardados del storage
  Future<void> _loadFromStorage() async {
    try {
      final token = await _storage.read(key: _keyAccessToken);
      final userDataJson = await _storage.read(key: _keyUserData);

      if (token != null && userDataJson != null) {
        _accessToken = token;
        final userMap = json.decode(userDataJson) as Map<String, dynamic>;
        _usuario = Usuario.fromJson(userMap);
        debugPrint('✅ Usuario cargado desde storage: ${_usuario?.usuario}');
      } else {
        debugPrint('ℹ️ No hay datos de usuario guardados');
      }
    } catch (e) {
      debugPrint('❌ Error cargando datos del storage: $e');
      await clearAuth();
    }
  }

  /// Guarda los datos de autenticación después del login/registro
  Future<void> saveAuthData(AuthResponse authResponse) async {
    try {
      _accessToken = authResponse.accessToken;
      _usuario = authResponse.usuario;

      await _storage.write(key: _keyAccessToken, value: _accessToken);
      await _storage.write(
        key: _keyUserData,
        value: json.encode(_usuario!.toJson()),
      );

      debugPrint('✅ Datos de autenticación guardados');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error guardando datos de autenticación: $e');
      rethrow;
    }
  }

  /// Limpia todos los datos de autenticación (logout)
  Future<void> clearAuth() async {
    try {
      await _storage.delete(key: _keyAccessToken);
      await _storage.delete(key: _keyUserData);

      _accessToken = null;
      _usuario = null;

      debugPrint('✅ Datos de autenticación eliminados');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error limpiando autenticación: $e');
      rethrow;
    }
  }

  /// Actualiza el token de acceso (para refresh token)
  Future<void> updateAccessToken(String newToken) async {
    try {
      _accessToken = newToken;
      await _storage.write(key: _keyAccessToken, value: newToken);
      debugPrint('✅ Token actualizado');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error actualizando token: $e');
      rethrow;
    }
  }

  /// Actualiza los datos del usuario
  Future<void> updateUsuario(Usuario nuevoUsuario) async {
    try {
      _usuario = nuevoUsuario;
      await _storage.write(
        key: _keyUserData,
        value: json.encode(_usuario!.toJson()),
      );
      debugPrint('✅ Datos de usuario actualizados');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error actualizando usuario: $e');
      rethrow;
    }
  }

  // ==================== MÉTODOS DE AUTENTICACIÓN ====================

  /// Login de usuario
  Future<ApiResponse<AuthResponse>> login({
    required String usuario,
    required String contrasena,
  }) async {
    final response = await AuthApiService.login(
      usuario: usuario,
      contrasena: contrasena,
    );

    if (response.isSuccess && response.data != null) {
      await saveAuthData(response.data!);
    }

    return response;
  }

  /// Registro de usuario
  Future<ApiResponse<AuthResponse>> register({
    required String usuario,
    required String contrasena,
    required String nombres,
    required String apellidos,
    required int edad,
    required String sexo,
  }) async {
    final response = await AuthApiService.register(
      usuario: usuario,
      contrasena: contrasena,
      nombres: nombres,
      apellidos: apellidos,
      edad: edad,
      sexo: sexo,
    );

    print("respuesta registro ${response.data}");

    if (response.isSuccess && response.data != null) {
      await saveAuthData(response.data!);
    }

    return response;
  }

  /// Logout
  Future<ApiResponse<dynamic>> logout() async {
    if (_accessToken == null) {
      await clearAuth();
      return ApiResponse.success(description: 'Sesión cerrada');
    }

    final response = await AuthApiService.logout(_accessToken!);

    // Limpiar datos locales independientemente del resultado
    await clearAuth();

    return response;
  }

  /// Recuperar contraseña
  Future<ApiResponse<dynamic>> forgotPassword({
    required String usuario,
  }) async {
    return await AuthApiService.forgotPassword(usuario: usuario);
  }

  /// Reset contraseña
  Future<ApiResponse<dynamic>> resetPassword({
    required String token,
    required String nuevaContrasena,
  }) async {
    return await AuthApiService.resetPassword(
      token: token,
      nuevaContrasena: nuevaContrasena,
    );
  }

  /// Registro de usuario CON IMAGEN (multipart)
  /// Se llama después de verificar que la imagen tiene un rostro
  Future<ApiResponse<AuthResponse>> registerWithImage({
    required String usuario,
    required String contrasena,
    required String nombres,
    required String apellidos,
    required int edad,
    required String sexo,
    required String fotoPerfilPath,
  }) async {
    final response = await AuthApiService.registerWithImage(
      usuario: usuario,
      contrasena: contrasena,
      nombres: nombres,
      apellidos: apellidos,
      edad: edad,
      sexo: sexo,
      fotoPerfil: File(fotoPerfilPath),
    );

    if (response.isSuccess && response.data != null) {
      await saveAuthData(response.data!);
    }

    return response;
  }
}
