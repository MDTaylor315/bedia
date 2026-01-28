// lib/utils/dialog_helper.dart
import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';

class DialogHelper {
  /// Muestra un diálogo de carga
  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  CircularProgressIndicator(color: AppTheme.primaryColor),
                  SizedBox(height: 16),
                  Text(
                    'Cargando...',
                    style: TextStyle(
                        fontSize: 16, color: AppTheme.primaryTextColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Muestra un diálogo de error
  static void showErrorDialog(
    BuildContext context,
    String message, {
    String title = 'Error',
    VoidCallback? onClose,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.primaryTextColor),
            ),
          ],
        ),
        content: Text(
          message,
          style: Theme.of(context)
              .textTheme
              .displaySmall
              ?.copyWith(color: AppTheme.primaryTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onClose?.call();
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  /// Muestra un diálogo de éxito
  static void showSuccessDialog(
    BuildContext context,
    String message, {
    String title = 'Éxito',
    VoidCallback? onClose,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 28),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.primaryTextColor),
            ),
          ],
        ),
        content: Text(
          message,
          style: Theme.of(context)
              .textTheme
              .displaySmall
              ?.copyWith(color: AppTheme.primaryTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onClose?.call();
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  /// Muestra un SnackBar de éxito
  static void showSuccessSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  /// Muestra un SnackBar de error
  static void showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
