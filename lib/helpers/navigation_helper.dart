import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/camera_provider.dart';
import '../screens/new_member_screen.dart';

/// Helper para navegar a pantallas con cámara de forma segura
class CameraNavigationHelper {
  /// Navega a NewMemberScreen con manejo seguro de cámara
  static Future<void> navigateToNewMember(
    BuildContext context, {
    bool isFirstLogin = false,
  }) async {
    try {
      // Asegurar que el provider de cámara esté disponible
      final cameraProvider = context.read<CameraProvider>();

      // Resetear cualquier estado previo (opcional)
      if (cameraProvider.controller != null) {
        // La cámara ya está en uso, solo navegar
      }

      // Navegar a la pantalla
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NewMemberScreen(isFirstLogin: isFirstLogin),
        ),
      );

      // Cleanup después de volver (opcional)
      // Si quieres liberar recursos al salir de la pantalla
      // await cameraProvider.disposeController();
    } catch (e) {
      debugPrint('Error navegando a NewMemberScreen: $e');

      // Mostrar mensaje al usuario (opcional)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al abrir la cámara'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// Navega con rutas nombradas (si usas named routes)
  /// Para pasar parámetros con named routes, usa navigateToNewMember en su lugar
  static Future<void> navigateToNewMemberNamed(BuildContext context) async {
    try {
      // Usa navigateToNewMember con isFirstLogin = false por defecto
      await navigateToNewMember(context, isFirstLogin: false);
    } catch (e) {
      debugPrint('Error navegando a NewMemberScreen: $e');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al abrir la cámara'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
