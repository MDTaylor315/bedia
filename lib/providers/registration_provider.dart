// lib/providers/registration_provider.dart
import 'dart:io';
import 'package:flutter/material.dart';

/// Provider para mantener los datos temporales durante el flujo de registro
/// Pasos:
/// 1. RegisterScreen: Usuario llena formulario → guarda en este provider y navega a NewMemberScreen
/// 2. NewMemberScreen: Toma foto → verifica con API → registra usando estos datos
class RegistrationProvider with ChangeNotifier {
  // Datos del formulario de registro
  String? _usuario;
  String? _contrasena;
  String? _nombres;
  String? _apellidos;
  int? _edad;
  String? _sexo;

  // Foto verificada
  File? _fotoPerfil;
  bool? _faceDetected;

  // Getters
  String? get usuario => _usuario;
  String? get contrasena => _contrasena;
  String? get nombres => _nombres;
  String? get apellidos => _apellidos;
  int? get edad => _edad;
  String? get sexo => _sexo;
  File? get fotoPerfil => _fotoPerfil;
  bool? get faceDetected => _faceDetected;

  /// Guarda los datos del formulario de registro
  void setRegistrationData({
    required String usuario,
    required String contrasena,
    required String nombres,
    required String apellidos,
    required int edad,
    required String sexo,
  }) {
    _usuario = usuario;
    _contrasena = contrasena;
    _nombres = nombres;
    _apellidos = apellidos;
    _edad = edad;
    _sexo = sexo;
    notifyListeners();
  }

  /// Guarda la foto verificada
  void setFotoPerfil(File foto) {
    _fotoPerfil = foto;
    notifyListeners();
  }

  /// Marca que la imagen fue verificada con rostro
  void setFaceDetected(bool detected) {
    _faceDetected = detected;
    notifyListeners();
  }

  /// Retorna true si todos los datos necesarios están disponibles
  bool get isComplete =>
      _usuario != null &&
      _contrasena != null &&
      _nombres != null &&
      _apellidos != null &&
      _edad != null &&
      _sexo != null &&
      _fotoPerfil != null &&
      _faceDetected == true;

  /// Limpia todos los datos (después de registro exitoso o cancellation)
  void clear() {
    _usuario = null;
    _contrasena = null;
    _nombres = null;
    _apellidos = null;
    _edad = null;
    _sexo = null;
    _fotoPerfil = null;
    _faceDetected = null;
    notifyListeners();
  }
}
