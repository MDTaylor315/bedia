import 'package:flutter/material.dart';
import 'api_service.dart';

class IncidentApiService {
  /// Obtener incidencias de una cámara
  /// GET /api/incidencias/:idCamara
  /// Este método devuelve los incidentes/alertas de una cámara específica
  static Future<ApiResponse<List<dynamic>>> obtenerIncidencias({
    required int idCamara,
    String? token,
  }) async {
    return await ApiService.request<List<dynamic>>(
      endpoint: 'incidencias/$idCamara',
      method: 'GET',
      token: token,
      fromJson: (json) {
        if (json is List) {
          debugPrint(
              '📊 IncidentApiService: ${json.length} incidencias obtenidas para cámara $idCamara');
          return json;
        }
        return [];
      },
    );
  }
}
