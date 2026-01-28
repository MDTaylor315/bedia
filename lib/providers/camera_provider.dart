import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraStatus {
  initial,
  loading,
  ready,
  error,
  permissionDenied,
  noCameraAvailable
}

class CameraProvider extends ChangeNotifier {
  CameraController? _controller;
  CameraStatus _status = CameraStatus.initial;
  String _errorMessage = '';
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 1; // 1 = frontal, 0 = trasera
  bool _isInitializing = false; // Flag para evitar inicializaciones múltiples
  int _retryCount = 0;
  static const int _maxRetries = 3;

  // Getters
  CameraController? get controller => _controller;
  CameraStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isReady => _status == CameraStatus.ready && _controller != null;
  bool get isFrontCamera => _selectedCameraIndex == 1;

  /// Inicializa la cámara frontal con protección contra reintentos múltiples
  Future<void> initializeCamera() async {
    try {
      // Evitar inicializaciones múltiples
      if (_isInitializing || _status == CameraStatus.ready) {
        debugPrint('CameraProvider: Ya está inicializando o lista');
        return;
      }

      _isInitializing = true;
      _retryCount = 0;

      try {
        _updateStatus(CameraStatus.loading);

        // 1. Verificar permisos
        final hasPermission = await _checkAndRequestPermission();
        if (!hasPermission) {
          if (_isInitializing) {
            _updateStatus(CameraStatus.permissionDenied);
            _errorMessage = 'Permiso de cámara denegado';
          }
          _isInitializing = false;
          return;
        }

        // 2. Obtener cámaras disponibles
        try {
          _cameras = await availableCameras().timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Timeout obteniendo cámaras');
            },
          );
        } catch (e) {
          if (_isInitializing) {
            _handleError('Error al obtener cámaras: $e');
          }
          _isInitializing = false;
          return;
        }

        if (_cameras.isEmpty) {
          if (_isInitializing) {
            _updateStatus(CameraStatus.noCameraAvailable);
            _errorMessage = 'No hay cámaras disponibles en el dispositivo';
          }
          _isInitializing = false;
          return;
        }

        // 3. Seleccionar cámara frontal (o trasera si no hay frontal)
        CameraDescription selectedCamera;
        if (_cameras.length > 1) {
          selectedCamera = _cameras[1]; // Frontal
          _selectedCameraIndex = 1;
        } else {
          selectedCamera = _cameras[0]; // Trasera como fallback
          _selectedCameraIndex = 0;
        }

        // 4. Crear y configurar el controlador con reintentos
        await _initializeControllerWithRetry(selectedCamera);
      } catch (e) {
        if (_isInitializing) {
          _handleError('Error inesperado al inicializar cámara: $e');
        }
      } finally {
        _isInitializing = false;
      }
    } catch (e) {
      debugPrint('ERROR CRÍTICO EN initializeCamera: $e');
      _isInitializing = false;
      try {
        _updateStatus(CameraStatus.error);
      } catch (_) {}
    }
  }

  /// Inicializa el controlador con reintentos automáticos
  Future<void> _initializeControllerWithRetry(CameraDescription camera) async {
    while (_retryCount < _maxRetries) {
      try {
        if (!_isInitializing) {
          return; // Provider fue desechado durante el reintentos
        }

        await _initializeController(camera);
        return; // Éxito
      } catch (e) {
        _retryCount++;
        debugPrint('CameraProvider: Intento $_retryCount fallido: $e');

        if (_retryCount < _maxRetries) {
          // Esperar antes de reintentar
          await Future.delayed(Duration(milliseconds: 500 * _retryCount));
        } else {
          // Después de máximos intentos, reportar error
          if (_isInitializing) {
            _handleError(
                'No se pudo inicializar la cámara después de $_maxRetries intentos');
          }
          return;
        }
      }
    }
  }

  /// Inicializa el controlador de cámara de forma segura
  Future<void> _initializeController(CameraDescription camera) async {
    try {
      // Dispose del controlador anterior si existe
      await _disposeController();

      // Crear controlador con timeout
      try {
        _controller = CameraController(
          camera,
          ResolutionPreset.high,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        );
      } catch (e) {
        debugPrint('Error creando CameraController: $e');
        rethrow;
      }

      // Inicializar con timeout
      try {
        await _controller!.initialize().timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            throw Exception('Timeout inicializando controlador de cámara');
          },
        );
      } catch (e) {
        debugPrint('Error inicializando CameraController: $e');
        await _disposeController();
        rethrow;
      }

      // Verificar que el controlador sigue siendo válido
      if (_controller != null && _controller!.value.isInitialized) {
        _updateStatus(CameraStatus.ready);
        _errorMessage = '';
        debugPrint('CameraProvider: Cámara inicializada correctamente');
      } else {
        debugPrint(
            'CameraProvider: Controlador no se inicializó correctamente');
        await _disposeController();
        throw Exception('Controlador no se inicializó correctamente');
      }
    } catch (e) {
      debugPrint('Error en _initializeController: $e');
      rethrow;
    }
  }

  /// Verifica y solicita permisos de cámara
  Future<bool> _checkAndRequestPermission() async {
    try {
      var status = await Permission.camera.status;

      if (status.isGranted) {
        return true;
      }

      if (status.isDenied) {
        status = await Permission.camera.request();
        return status.isGranted;
      }

      if (status.isPermanentlyDenied) {
        debugPrint('Permisos de cámara permanentemente denegados');
        return false;
      }

      return false;
    } catch (e) {
      debugPrint('Error verificando permisos: $e');
      return false;
    }
  }

  /// Cambia entre cámara frontal y trasera de forma segura
  Future<void> switchCamera() async {
    try {
      if (_cameras.length < 2 || _status != CameraStatus.ready) {
        debugPrint('CameraProvider: No se puede cambiar cámara');
        return;
      }

      if (_isInitializing) {
        debugPrint('CameraProvider: Ya está inicializando');
        return;
      }

      try {
        _updateStatus(CameraStatus.loading);
        _selectedCameraIndex = _selectedCameraIndex == 0 ? 1 : 0;
        await _initializeControllerWithRetry(_cameras[_selectedCameraIndex]);
      } catch (e) {
        _handleError('Error al cambiar cámara: $e');
      }
    } catch (e) {
      debugPrint('Error crítico en switchCamera: $e');
      try {
        _updateStatus(CameraStatus.error);
      } catch (_) {}
    }
  }

  /// Toma una foto de forma segura
  Future<XFile?> takePicture() async {
    try {
      if (_controller == null) {
        _handleError('Controlador es null');
        return null;
      }

      if (!_controller!.value.isInitialized) {
        _handleError('Cámara no inicializada para tomar foto');
        return null;
      }

      // Verificar que no esté tomando foto ya
      if (_controller!.value.isTakingPicture) {
        debugPrint('CameraProvider: Ya se está tomando una foto');
        return null;
      }

      final image = await _controller!.takePicture().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout al tomar foto');
        },
      );

      return image;
    } catch (e) {
      _handleError('Error al tomar foto: $e');
      return null;
    }
  }

  /// Abre configuración de permisos
  Future<void> openAppSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      debugPrint('Error abriendo configuración: $e');
    }
  }

  /// Reintenta inicializar la cámara de forma segura
  Future<void> retry() async {
    try {
      if (_isInitializing) {
        debugPrint('CameraProvider: Ya está inicializando');
        return;
      }
      _retryCount = 0;
      await initializeCamera();
    } catch (e) {
      debugPrint('Error crítico en retry: $e');
      try {
        _updateStatus(CameraStatus.error);
      } catch (_) {}
    }
  }

  /// Actualiza el estado de forma ultra-segura
  void _updateStatus(CameraStatus newStatus) {
    try {
      _status = newStatus;
      try {
        notifyListeners();
      } catch (e) {
        debugPrint('Error en notifyListeners (updateStatus): $e');
      }
    } catch (e) {
      debugPrint('Error crítico en _updateStatus: $e');
    }
  }

  /// Maneja errores de forma segura
  void _handleError(String error) {
    try {
      debugPrint('CameraProvider Error: $error');
      _errorMessage = error;
      _updateStatus(CameraStatus.error);
    } catch (e) {
      debugPrint('Error crítico en _handleError: $e');
    }
  }

  /// Libera recursos del controlador de forma ultra-segura
  Future<void> _disposeController() async {
    try {
      if (_controller != null) {
        try {
          // Verificar si está inicializado antes de liberar
          if (_controller!.value.isInitialized) {
            try {
              await _controller!.dispose().timeout(
                const Duration(seconds: 5),
                onTimeout: () {
                  throw Exception('Timeout disposing controller');
                },
              );
            } catch (e) {
              debugPrint('Error disposing camera controller: $e');
            }
          }
        } catch (e) {
          debugPrint('Error checking controller state: $e');
        }
        _controller = null;
        debugPrint('CameraProvider: Controlador liberado');
      }
    } catch (e) {
      debugPrint('Error crítico en _disposeController: $e');
      _controller = null; // Asegurar que se pone en null
    }
  }

  @override
  void dispose() {
    try {
      // Limpiar controlador de forma segura y sincrónica
      if (_controller != null) {
        try {
          if (_controller!.value.isInitialized) {
            _controller!.dispose().catchError((e) {
              debugPrint('Error disposing controller: $e');
            });
          }
        } catch (e) {
          debugPrint('Error checking controller state: $e');
        }
        _controller = null;
      }

      // Limpiar flags
      _isInitializing = false;
      _status = CameraStatus.initial;
    } catch (e) {
      debugPrint('Error en dispose: $e');
    }
    super.dispose();
  }
}
