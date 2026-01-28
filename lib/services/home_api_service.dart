// lib/services/home_api_service.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/home_model.dart';

class HomeApiService {
  /// Crear nuevo hogar con imagen
  /// POST /api/hogares
  /// Body (multipart form-data):
  ///   - idUsuario: int
  ///   - nombre: string
  ///   - direccion: string
  ///   - imagen: File
  static Future<ApiResponse<Home>> crearHogar({
    required int idUsuario,
    required String nombre,
    required String direccion,
    required File imagen,
    String? token,
  }) async {
    return await ApiService.multipartRequest<Home>(
      endpoint: 'hogares',
      method: 'POST',
      fields: {
        'idUsuario': idUsuario,
        'nombre': nombre,
        'direccion': direccion,
      },
      files: {
        'imagen': imagen,
      },
      token: token,
      fromJson: (json) => Home.fromJson(json),
    );
  }

  /// Obtener todos los hogares del usuario
  /// GET /api/hogares
  static Future<ApiResponse<List<Home>>> obtenerHogares({
    String? token,
  }) async {
    return await ApiService.request<List<Home>>(
      endpoint: 'hogares',
      method: 'GET',
      token: token,
      fromJson: (json) {
        if (json is List) {
          return json
              .map((item) => Home.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  /// Obtener todos los hogares del usuario por ID
  /// GET /api/hogares/:idUsuario
  /// Retorna todos los hogares del usuario incluyendo espacios e invitados
  /// La respuesta tiene estructura: data[].hogar y data[].usuario
  static Future<ApiResponse<List<Home>>> obtenerHogaresPorUsuario({
    required int idUsuario,
    String? token,
  }) async {
    return await ApiService.request<List<Home>>(
      endpoint: 'hogares/$idUsuario',
      method: 'GET',
      token: token,
      fromJson: (json) {
        if (json is List) {
          debugPrint(
              '🔍 HomeApiService: obtenerHogaresPorUsuario received ${json.length} items');
          return json
              .asMap()
              .entries
              .map((entry) {
                int index = entry.key;
                var item = entry.value;
                if (item is Map<String, dynamic>) {
                  // El servidor retorna { "hogar": {...}, "usuario": {...} }
                  // Extraer solo el hogar
                  final hogarData = item['hogar'] as Map<String, dynamic>?;
                  if (hogarData != null) {
                    // Debug: mostrar todos los campos del hogar
                    debugPrint(
                        '📦 Item $index hogar fields: ${hogarData.keys.toList()}');
                    debugPrint('  - nombre: ${hogarData['nombre']}');
                    debugPrint('  - direccion: ${hogarData['direccion']}');
                    debugPrint('  - imagen: ${hogarData['imagen']}');
                    debugPrint('  - imagenUrl: ${hogarData['imagenUrl']}');
                    debugPrint('  - image: ${hogarData['image']}');
                    debugPrint('  - photo: ${hogarData['photo']}');
                    debugPrint(
                        '  - idHogar: ${hogarData['idHogar']} (type: ${hogarData['idHogar'].runtimeType})');

                    // Si el hogar no tiene idHogar, usar el índice + 1 como fallback
                    if (hogarData['idHogar'] == null) {
                      hogarData['idHogar'] = index + 1;
                      debugPrint('  ✏️ Assigned idHogar: ${index + 1}');
                    }

                    final home = Home.fromJson(hogarData);
                    debugPrint(
                        '✅ HomeApiService: Hogar creado: ${home.nombre} (id: ${home.idHogar}, imagen: ${home.imagenUrl != null ? 'SÍ' : 'NO'})');
                    return home;
                  } else {
                    debugPrint('⚠️ Item $index has no hogar field');
                  }
                }
                return null;
              })
              .whereType<Home>()
              .toList();
        } else {
          debugPrint('⚠️ obtenerHogaresPorUsuario: Response is not a List');
        }
        return [];
      },
    );
  }

  /// Obtener un hogar específico
  /// GET /api/hogares/:id
  static Future<ApiResponse<Home>> obtenerHogar({
    required int id,
    String? token,
  }) async {
    return await ApiService.request<Home>(
      endpoint: 'hogares/$id',
      method: 'GET',
      token: token,
      fromJson: (json) => Home.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Actualizar un hogar
  /// PUT /api/hogares/:id
  static Future<ApiResponse<Home>> actualizarHogar({
    required int id,
    required String nombre,
    required String direccion,
    String? token,
  }) async {
    return await ApiService.request<Home>(
      endpoint: 'hogares/$id',
      method: 'PUT',
      body: {
        'nombre': nombre,
        'direccion': direccion,
      },
      token: token,
      fromJson: (json) => Home.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Eliminar un hogar
  /// DELETE /api/hogares/:id
  static Future<ApiResponse<void>> eliminarHogar({
    required int id,
    String? token,
  }) async {
    return await ApiService.request<void>(
      endpoint: 'hogares/$id',
      method: 'DELETE',
      token: token,
    );
  }

  /// Crear nuevo espacio en un hogar
  /// POST /api/espacios
  /// Body (JSON):
  ///   - idHogar: int
  ///   - nombre: string
  static Future<ApiResponse<Space>> crearEspacio({
    required int idHogar,
    required String nombre,
    String? token,
  }) async {
    return await ApiService.request<Space>(
      endpoint: 'espacios',
      method: 'POST',
      body: {
        'idHogar': idHogar,
        'nombre': nombre,
      },
      token: token,
      fromJson: (json) => Space.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Obtener todos los espacios de un hogar
  /// GET /api/espacios?idHogar=:id
  static Future<ApiResponse<List<Space>>> obtenerEspacios({
    required int idHogar,
    String? token,
  }) async {
    return await ApiService.request<List<Space>>(
      endpoint: 'espacios?idHogar=$idHogar',
      method: 'GET',
      token: token,
      fromJson: (json) {
        if (json is List) {
          return json
              .map((item) => Space.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  /// Obtener un espacio específico
  /// GET /api/espacios/:id
  static Future<ApiResponse<Space>> obtenerEspacio({
    required int id,
    String? token,
  }) async {
    return await ApiService.request<Space>(
      endpoint: 'espacios/$id',
      method: 'GET',
      token: token,
      fromJson: (json) => Space.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Actualizar un espacio
  /// PUT /api/espacios/:id
  static Future<ApiResponse<Space>> actualizarEspacio({
    required int id,
    required String nombre,
    String? token,
  }) async {
    return await ApiService.request<Space>(
      endpoint: 'espacios/$id',
      method: 'PUT',
      body: {
        'nombre': nombre,
      },
      token: token,
      fromJson: (json) => Space.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Eliminar un espacio
  /// DELETE /api/espacios/:id
  static Future<ApiResponse<void>> eliminarEspacio({
    required int id,
    String? token,
  }) async {
    return await ApiService.request<void>(
      endpoint: 'espacios/$id',
      method: 'DELETE',
      token: token,
    );
  }

  /// Crear un nuevo invitado/familiar
  /// POST /api/invitados
  /// Body: {idHogar, idUsuario, nombre, apellido, dni, tipoInvitado}
  static Future<ApiResponse<Guest>> crearInvitado({
    required int idHogar,
    required int idUsuario,
    required String nombre,
    required String apellido,
    required String dni,
    required String tipoInvitado,
    String? token,
  }) async {
    return await ApiService.request<Guest>(
      endpoint: 'invitados',
      method: 'POST',
      body: {
        'idHogar': idHogar,
        'idUsuario': idUsuario,
        'nombre': nombre,
        'apellido': apellido,
        'dni': dni,
        'tipoInvitado': tipoInvitado,
      },
      token: token,
      fromJson: (json) => Guest.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Obtener invitados de un hogar
  /// GET /api/invitados?idHogar=:id
  static Future<ApiResponse<List<Guest>>> obtenerInvitados({
    required int idHogar,
    String? token,
  }) async {
    return await ApiService.request<List<Guest>>(
      endpoint: 'invitados?idHogar=$idHogar',
      method: 'GET',
      token: token,
      fromJson: (json) {
        if (json is List) {
          return json
              .map((item) => Guest.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  /// Eliminar un invitado
  /// DELETE /api/invitados/:id
  static Future<ApiResponse<void>> eliminarInvitado({
    required int id,
    String? token,
  }) async {
    return await ApiService.request<void>(
      endpoint: 'invitados/$id',
      method: 'DELETE',
      token: token,
    );
  }
}
