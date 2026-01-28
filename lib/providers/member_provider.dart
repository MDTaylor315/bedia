import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/member_model.dart';

class MemberProvider extends ChangeNotifier {
  Member? _currentMember;
  List<Member> _members = [];
  bool _isLoading = false;
  String? _error;
  bool _isDisposed = false;

  Member? get currentMember => _currentMember;
  List<Member> get members => _members;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Inicia un nuevo miembro con foto capturada
  void startNewMember(String photoPath) {
    if (_isDisposed) return;

    _currentMember = Member(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: '',
      accessType: 'Miembro',
      photoPath: photoPath,
      createdAt: DateTime.now(),
    );
    _error = null;
    _safeNotifyListeners();
  }

  /// Actualiza los datos del miembro actual
  void updateCurrentMember({
    String? name,
    String? accessType,
  }) {
    if (_isDisposed || _currentMember == null) return;

    _currentMember = _currentMember!.copyWith(
      name: name ?? _currentMember!.name,
      accessType: accessType ?? _currentMember!.accessType,
    );
    _error = null;
    _safeNotifyListeners();
  }

  /// Simula la validación del rostro (se llamará con la API real)
  void setValidationResult({required bool success, String? message}) {
    if (_isDisposed) return;

    if (!success) {
      _error = message ?? 'No se detectó un rostro válido';
    }
    _safeNotifyListeners();
  }

  /// Simula guardar un miembro (se llamará con la API real)
  void saveMemberSuccess(Member member) {
    if (_isDisposed) return;

    _members.add(member);
    _currentMember = null;
    _error = null;
    _safeNotifyListeners();
  }

  /// Limpia los datos actuales
  void clearCurrentMember() {
    if (_isDisposed) return;

    _currentMember = null;
    _error = null;
    _safeNotifyListeners();
  }

  /// Limpia el error
  void clearError() {
    if (_isDisposed) return;

    _error = null;
    _safeNotifyListeners();
  }

  /// Método seguro para notificar listeners, esperando a que el widget tree esté desbloqueado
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
      debugPrint('Error notifying MemberProvider listeners: $e');
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      super.dispose();
    } catch (e) {
      debugPrint('Error disposing MemberProvider: $e');
    }
  }
}
