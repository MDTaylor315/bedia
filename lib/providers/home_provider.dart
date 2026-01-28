import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/home_model.dart';
import '../services/home_api_service.dart';

class HomeProvider extends ChangeNotifier {
  List<Home> _homes = [];
  Home? _currentHome;
  List<Guest> _guests = [];
  bool _isLoading = false;
  String? _error;
  bool _isDisposed = false;

  List<Home> get homes => _homes;
  Home? get currentHome => _currentHome;
  List<Guest> get guests => _guests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Crea un hogar con imagen mediante API
  /// Requiere: nombre, dirección, imagen, idUsuario (del AuthProvider)
  Future<bool> createHome({
    required String nombre,
    required String direccion,
    required String imagenPath,
    required int idUsuario,
    required String token,
  }) async {
    if (_isDisposed) return false;

    _setLoading(true);
    _error = null;

    try {
      final imagenFile = File(imagenPath);

      if (!await imagenFile.exists()) {
        _error = 'El archivo de imagen no existe';
        _safeNotifyListeners();
        return false;
      }

      // Llamar a la API
      final response = await HomeApiService.crearHogar(
        idUsuario: idUsuario,
        nombre: nombre,
        direccion: direccion,
        imagen: imagenFile,
        token: token,
      );

      if (_isDisposed) return false;

      if (response.isSuccess && response.data != null) {
        // Agregar el hogar a la lista local
        _homes.add(response.data!);
        _currentHome = response.data;
        _safeNotifyListeners();

        debugPrint('✅ HomeProvider: Hogar creado exitosamente: $nombre');
        return true;
      } else {
        _error = response.error?.message ?? 'Error al crear el hogar';
        _safeNotifyListeners();
        debugPrint('❌ Error en createHome: ${response.error?.message}');
        return false;
      }
    } catch (e) {
      if (_isDisposed) return false;
      _error = 'Error al crear el hogar: $e';
      _safeNotifyListeners();
      debugPrint('❌ Error en createHome: $e');
      return false;
    } finally {
      if (!_isDisposed) {
        _setLoading(false);
      }
    }
  }

  /// Carga todos los hogares del usuario desde la API
  /// GET /api/hogares/:idUsuario
  /// Retorna todos los hogares del usuario incluyendo espacios e invitados
  Future<bool> loadUserHomes({
    required int idUsuario,
    required String token,
  }) async {
    if (_isDisposed) return false;

    _setLoading(true);
    _error = null;

    try {
      final response = await HomeApiService.obtenerHogaresPorUsuario(
        idUsuario: idUsuario,
        token: token,
      );

      if (_isDisposed) return false;

      if (response.isSuccess && response.data != null) {
        _homes = response.data!;

        // Establecer el primer hogar como actual si no hay uno seleccionado
        if (_homes.isNotEmpty && _currentHome == null) {
          _currentHome = _homes.first;
        }

        _safeNotifyListeners();
        debugPrint(
            '✅ HomeProvider: ${_homes.length} hogares cargados exitosamente');
        return true;
      } else {
        _error = response.error?.message ?? 'Error al cargar los hogares';
        _safeNotifyListeners();
        debugPrint('❌ Error en loadUserHomes: ${response.error?.message}');
        return false;
      }
    } catch (e) {
      if (_isDisposed) return false;
      _error = 'Error al cargar los hogares: $e';
      _safeNotifyListeners();
      debugPrint('❌ Error en loadUserHomes: $e');
      return false;
    } finally {
      if (!_isDisposed) {
        _setLoading(false);
      }
    }
  }

  /// Crea un espacio en un hogar mediante API
  /// Requiere: idHogar, nombre, token
  Future<bool> createSpace({
    required int idHogar,
    required String nombre,
    required String token,
  }) async {
    if (_isDisposed) return false;

    _setLoading(true);
    _error = null;

    try {
      // Llamar a la API
      final response = await HomeApiService.crearEspacio(
        idHogar: idHogar,
        nombre: nombre,
        token: token,
      );

      if (_isDisposed) return false;

      if (response.isSuccess && response.data != null) {
        // Encontrar el hogar y agregar el espacio
        final homeIndex = _homes.indexWhere((h) => h.idHogar == idHogar);
        if (homeIndex != -1) {
          final updatedSpaces = List<Space>.from(_homes[homeIndex].espacios);
          updatedSpaces.add(response.data!);
          _homes[homeIndex] =
              _homes[homeIndex].copyWith(espacios: updatedSpaces);

          // Si es el hogar actual, actualizar también
          if (_currentHome?.idHogar == idHogar) {
            _currentHome = _homes[homeIndex];
          }
        }

        _safeNotifyListeners();
        debugPrint('✅ HomeProvider: Espacio creado exitosamente: $nombre');
        return true;
      } else {
        _error = response.error?.message ?? 'Error al crear el espacio';
        _safeNotifyListeners();
        debugPrint('❌ Error en createSpace: ${response.error?.message}');
        return false;
      }
    } catch (e) {
      if (_isDisposed) return false;
      _error = 'Error al crear el espacio: $e';
      _safeNotifyListeners();
      debugPrint('❌ Error en createSpace: $e');
      return false;
    } finally {
      if (!_isDisposed) {
        _setLoading(false);
      }
    }
  }

  /// Simula agregar una cámara a un espacio - DEPRECATED
  /// Este método no se usa más, las cámaras vienen con los espacios del API
  Future<void> addCameraToSpace({
    required String spaceId,
    required String streamUrl,
  }) async {
    if (_isDisposed) return;

    _setLoading(true);
    _error = null;

    try {
      debugPrint('⚠️ addCameraToSpace: Método no implementado con API real');
      // Las cámaras ahora vienen del endpoint GET /api/espacios
      // No se agregan localmente
      return;
    } catch (e) {
      if (_isDisposed) return;
      _error = 'Error al agregar la cámara: $e';
      _safeNotifyListeners();
      debugPrint('Error en addCameraToSpace: $e');
    } finally {
      if (!_isDisposed) {
        _setLoading(false);
      }
    }
  }

  /// Selecciona un hogar actual (sin notificar listeners para evitar conflictos de build)
  void selectHome(String homeId) {
    if (_isDisposed) return;

    try {
      final id = int.parse(homeId);
      final home = _homes.firstWhere(
        (h) => h.idHogar == id,
        orElse: () => throw Exception('Hogar no encontrado'),
      );

      _currentHome = home;
      _error = null;

      debugPrint('✅ HomeProvider: Hogar seleccionado: ${home.nombre}');

      // NO notificar aquí - solo cambiar el estado
      // La siguiente pantalla (home_monitoring_screen) ya consultará el currentHome
    } catch (e) {
      debugPrint('Error al seleccionar hogar: $e');
      _error = 'Hogar no encontrado';
    }
  }

  /// Obtiene los espacios del hogar actual
  List<Space> get currentHomeSpaces => _currentHome?.espacios ?? [];

  /// Limpia el error
  void clearError() {
    if (_isDisposed) return;

    _error = null;
    _safeNotifyListeners();
  }

  /// Establece el estado de carga
  void _setLoading(bool value) {
    _isLoading = value;
    _safeNotifyListeners();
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
      notifyListeners();
    }
  }

  /// Crear un nuevo invitado/familiar
  Future<bool> createGuest({
    required int idHogar,
    required int idUsuario,
    required String nombre,
    required String apellido,
    required String dni,
    required String tipoInvitado,
    required String token,
  }) async {
    if (_isDisposed) return false;

    try {
      final response = await HomeApiService.crearInvitado(
        idHogar: idHogar,
        idUsuario: idUsuario,
        nombre: nombre,
        apellido: apellido,
        dni: dni,
        tipoInvitado: tipoInvitado,
        token: token,
      );

      if (response.isSuccess && response.data != null) {
        _guests.add(response.data!);
        _safeNotifyListeners();
        return true;
      } else {
        _error = response.description;
        _safeNotifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error al crear invitado: $e';
      _safeNotifyListeners();
      return false;
    }
  }

  /// Cargar invitados de un hogar
  Future<bool> loadGuests({
    required int idHogar,
    required String token,
  }) async {
    if (_isDisposed) return false;

    _setLoading(true);
    _error = null;

    try {
      final response = await HomeApiService.obtenerInvitados(
        idHogar: idHogar,
        token: token,
      );

      if (response.isSuccess && response.data != null) {
        _guests = response.data!;
        _error = null;
        _setLoading(false);
        return true;
      } else {
        _error = response.description;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _error = 'Error al cargar invitados: $e';
      _setLoading(false);
      return false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
