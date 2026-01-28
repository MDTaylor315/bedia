import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class NewMemberScreenProvider extends ChangeNotifier {
  bool _isProcessing = false;
  bool _isDisposed = false;

  bool get isProcessing => _isProcessing;

  /// Notifica listeners de forma segura, esperando a que el widget tree esté desbloqueado
  void _safeNotifyListeners() {
    if (_isDisposed) return;

    try {
      // Si el árbol está bloqueado, esperar a que se debloquee
      if (WidgetsBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_isDisposed) {
            try {
              notifyListeners();
            } catch (e) {
              debugPrint('Error in deferred notifyListeners: $e');
            }
          }
        });
      } else {
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error in _safeNotifyListeners: $e');
    }
  }

  void setProcessing(bool value) {
    // Prevenir operaciones después de dispose
    if (_isDisposed) return;

    // Evitar notificaciones duplicadas
    if (_isProcessing != value) {
      _isProcessing = value;
      _safeNotifyListeners();
    }
  }

  void reset() {
    // Prevenir operaciones después de dispose
    if (_isDisposed) return;

    _isProcessing = false;
    _safeNotifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      _isProcessing = false;
      super.dispose();
    } catch (e) {
      debugPrint('Error disposing NewMemberScreenProvider: $e');
    }
  }
}
