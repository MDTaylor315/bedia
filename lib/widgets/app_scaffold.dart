import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Widget reutilizable que proporciona un diseño consistente con:
/// - Encabezado morado con textos y flecha atrás
/// - Cuerpo blanco con contenido
/// - Botón morado opcional en la parte inferior
///
/// Ejemplo de uso:
/// ```dart
/// AppScaffold(
///   title: 'Agrega tu hogar',
///   subtitle: 'Añade los primeros detalles',
///   showBackButton: true,
///   onBackPressed: () => Navigator.pop(context),
///   showActionButton: true,
///   actionButtonLabel: 'Continuar',
///   onActionPressed: () => print('Action!'),
///   child: Column(children: [...])
/// )
/// ```
class AppScaffold extends StatelessWidget {
  /// Título principal en el encabezado (texto blanco grande)
  final String title;

  /// Subtítulo en el encabezado (texto blanco más pequeño)
  final String? subtitle;

  /// Si mostrar el botón de flecha atrás
  final bool showBackButton;

  /// Callback cuando se presiona la flecha atrás
  final VoidCallback? onBackPressed;

  /// Widget hijo que se muestra en el cuerpo blanco
  final Widget child;

  /// Color del encabezado (por defecto morado)
  final Color headerColor;

  /// Color del texto del encabezado (por defecto blanco)
  final Color headerTextColor;

  /// Altura del encabezado (por defecto calcula automáticamente)
  final double headerHeight;

  /// Padding del cuerpo
  final EdgeInsets bodyPadding;

  /// Si mostrar el botón de acción en la parte inferior
  final bool showActionButton;

  /// Etiqueta del botón de acción
  final String actionButtonLabel;

  /// Callback cuando se presiona el botón de acción
  final VoidCallback? onActionPressed;

  /// Color del botón de acción
  final Color actionButtonColor;

  /// Altura del botón de acción
  final double actionButtonHeight;

  const AppScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    this.onBackPressed,
    required this.child,
    this.headerColor = AppTheme.primaryColor,
    this.headerTextColor = Colors.white,
    this.headerHeight = 240,
    this.bodyPadding = const EdgeInsets.symmetric(horizontal: 30.0),
    this.showActionButton = false,
    this.actionButtonLabel = 'Continuar',
    this.onActionPressed,
    this.actionButtonColor = AppTheme.primaryColor,
    this.actionButtonHeight = 55,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Capa 1: Encabezado morado con efecto curvo (SIN CAMBIOS)
            Container(
              padding: const EdgeInsets.only(top: 20.0),
              height: headerHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.elliptical(400, 200),
                ),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Botón atrás (solo si se muestra)
                    if (showBackButton)
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: headerTextColor),
                        onPressed: onBackPressed ??
                            () {
                              Navigator.pop(context);
                            },
                      )
                    else
                      const SizedBox(width: 48),

                    // Textos centrados
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center,
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle!,
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Espacio derecho
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),

            // Capa 2: Contenido blanco superpuesto más arriba
            Padding(
              padding: EdgeInsets.only(top: headerHeight * 0.5),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: bodyPadding,
                      child: child,
                    ),
                  ),
                  if (showActionButton) const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),

      // Botón de acción fijo en la parte inferior (solo si se muestra)
      bottomNavigationBar: showActionButton
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: SizedBox(
                  width: double.infinity,
                  height: actionButtonHeight,
                  child: ElevatedButton(
                    onPressed: onActionPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: actionButtonColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      actionButtonLabel,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
