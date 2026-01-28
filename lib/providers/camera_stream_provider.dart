import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/home_model.dart';
import '../services/incident_api_service.dart';

class CameraStreamProvider extends ChangeNotifier {
  Camera? _currentCamera;
  List<Incident> _incidents = [];
  bool _isLoadingIncidents = false;
  String? _error;
  Timer? _pollingTimer;
  bool _isDisposed = false;

  Camera? get currentCamera => _currentCamera;
  List<Incident> get incidents => _incidents;
  bool get isLoadingIncidents => _isLoadingIncidents;
  String? get error => _error;

  /// Inicia el streaming de una cámara y comienza el polling de incidencias
  /// NOTA: Llama addPostFrameCallback internamente para evitar setState durante build
  void startStreamingCamera({
    required Camera camera,
    required String token,
  }) {
    if (_isDisposed) return;

    _currentCamera = camera;
    _error = null;

    debugPrint('🎥 CameraStreamProvider: Iniciando stream de ${camera.nombre}');
    debugPrint('📡 URL Stream: ${camera.urlStream}');

    // Detener el polling anterior si existe
    _pollingTimer?.cancel();

    // Usar addPostFrameCallback para evitar setState durante build
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed) {
          _safeNotifyListeners();
          // Iniciar polling después de notificar
          _pollIncidents(token);
          _startPollingTimer(token);
        }
      });
    } else {
      _safeNotifyListeners();
      // Iniciar polling inmediatamente
      _pollIncidents(token);
      _startPollingTimer(token);
    }
  }

  /// Inicia el timer de polling cada 3 segundos
  void _startPollingTimer(String token) {
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_isDisposed) {
        _pollIncidents(token);
      }
    });
  }

  /// Polling privado para obtener incidencias cada 3 segundos
  Future<void> _pollIncidents(String token) async {
    if (_isDisposed || _currentCamera == null) return;

    _isLoadingIncidents = true;

    try {
      final response = await IncidentApiService.obtenerIncidencias(
        idCamara: _currentCamera!.idCamara,
        token: token,
      );

      if (_isDisposed) return;

      if (response.isSuccess && response.data != null) {
        // Parsear cada incidencia del array en el response
        _incidents = (response.data as List<dynamic>)
            .map((item) => Incident.fromJson(item as Map<String, dynamic>))
            .toList();
        _error = null;
        debugPrint('✅ Incidencias cargadas: ${_incidents.length}');

        // Notificar a los listeners de que tenemos nuevas incidencias
        _safeNotifyListeners();
      } else {
        _error = response.error?.message ?? 'Error al cargar incidencias';
        debugPrint('❌ Error en obtenerIncidencias: ${response.error?.message}');
        _safeNotifyListeners();
      }
    } catch (e) {
      if (_isDisposed) return;
      _error = 'Error al cargar incidencias: $e';
      debugPrint('❌ Error en _pollIncidents: $e');
      _safeNotifyListeners();
    } finally {
      if (!_isDisposed) {
        _isLoadingIncidents = false;
      }
    }
  }

  /// Notifica listeners de forma segura
  void _safeNotifyListeners() {
    if (_isDisposed) return;

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // Si estamos en el ciclo de construcción, postea el cambio
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          if (!_isDisposed) {
            notifyListeners();
          }
        } catch (e) {
          debugPrint('Error in deferred notifyListeners: $e');
        }
      });
    } else {
      try {
        notifyListeners();
      } catch (e) {
        debugPrint('Error in notifyListeners: $e');
      }
    }
  }

  /// Detener el streaming y el polling
  void stopStreaming() {
    if (_isDisposed) return;

    debugPrint('🛑 CameraStreamProvider: Deteniendo stream');
    _pollingTimer?.cancel();
    _currentCamera = null;
    _incidents = [];
    _safeNotifyListeners();
  }

  /// Limpiar recursos
  @override
  void dispose() {
    _isDisposed = true;
    _pollingTimer?.cancel();
    super.dispose();
  }
}
