import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import '../providers/camera_provider.dart';
import '../providers/member_provider.dart';
import '../providers/new_member_screen_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/registration_provider.dart';
import '../services/auth_api_service.dart';

class NewMemberScreen extends StatefulWidget {
  final bool isFirstLogin;

  const NewMemberScreen({
    super.key,
    this.isFirstLogin = false,
  });

  @override
  State<NewMemberScreen> createState() => _NewMemberScreenState();
}

class _NewMemberScreenState extends State<NewMemberScreen> {
  bool _isDisposed = false;
  late NewMemberScreenProvider _screenProvider;
  XFile? _capturedPhoto; // Variable para almacenar la foto capturada

  @override
  void initState() {
    super.initState();
    _isDisposed = false;

    try {
      // Guardar referencia al provider antes de usarlo
      _screenProvider = context.read<NewMemberScreenProvider>();

      // Inicializar cámara después de construir el widget de forma segura
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed && mounted) {
          try {
            final cameraProvider = context.read<CameraProvider>();
            if (cameraProvider.status == CameraStatus.initial) {
              cameraProvider.initializeCamera().catchError((e) {
                debugPrint('Error al inicializar cámara: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error al inicializar cámara: $e'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
                return null;
              });
            }
          } catch (e) {
            debugPrint('Error crítico al inicializar cámara: $e');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          }
        }
      });
    } catch (e) {
      debugPrint('Error crítico en initState: $e');
      _isDisposed = true;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;

    try {
      // Usar la referencia guardada en lugar de leer del contexto
      _screenProvider.reset();
    } catch (e) {
      debugPrint('Error al resetear screen provider en dispose: $e');
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          // Limpiar estado cuando se retrocede
          setState(() {
            _capturedPhoto = null;
          });
        }
      },
      child: Scaffold(
        /*appBar: AppBar(
          title: Padding(
            padding:
                EdgeInsets.only(left: MediaQuery.of(context).size.width * 0.1),
            child: const Column(
              children: [
              Text('Agrega un miembro o invitado',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryTextColor)),
              Text('Añade los primeros detalles',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.primaryTextColor))
            ],
          ),
        ),
      ),*/
        body: Consumer<CameraProvider>(
          builder: (context, cameraProvider, _) {
            try {
              return _buildCameraView(cameraProvider);
            } catch (e) {
              debugPrint('Error en _buildCameraView: $e');
              return _buildErrorFallback(e);
            }
          },
        ),
      ),
    );
  }

  Widget _buildErrorFallback(dynamic error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Error inesperado',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Detalles: ${error.toString()}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                try {
                  if (mounted) {
                    context.read<CameraProvider>().retry();
                  }
                } catch (e) {
                  debugPrint('Error al reintentar: $e');
                }
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraView(CameraProvider cameraProvider) {
    try {
      switch (cameraProvider.status) {
        case CameraStatus.initial:
        case CameraStatus.loading:
          return _buildLoadingView();

        case CameraStatus.ready:
          return _buildCameraPreview(cameraProvider);

        case CameraStatus.permissionDenied:
          return _buildPermissionDeniedView(cameraProvider);

        case CameraStatus.noCameraAvailable:
          return _buildNoCameraView();

        case CameraStatus.error:
          return _buildErrorView(cameraProvider);
      }
    } catch (e) {
      debugPrint('Error en switch de _buildCameraView: $e');
      rethrow;
    }
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text('Iniciando cámara...'),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              if (mounted) {
                context.read<CameraProvider>().retry();
              }
            },
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview(CameraProvider cameraProvider) {
    final controller = cameraProvider.controller;

    // Múltiples validaciones de seguridad
    if (controller == null) {
      debugPrint('NewMemberScreen: Controlador es null');
      return _buildLoadingView();
    }

    if (!controller.value.isInitialized) {
      debugPrint('NewMemberScreen: Controlador no inicializado');
      return _buildLoadingView();
    }

    // Validar que el preview size existe
    if (controller.value.previewSize == null) {
      debugPrint('NewMemberScreen: Preview size es null');
      return _buildLoadingView();
    }

    return Stack(
      children: [
        // Si hay foto capturada, mostrarla; si no, mostrar preview de cámara
        if (_capturedPhoto != null)
          SizedBox.expand(
            child: Image.file(
              File(_capturedPhoto!.path),
              fit: BoxFit.cover,
            ),
          )
        else
          _buildCameraPreviewContent(controller),

        // Overlay blanco con hueco circular (solo si no hay foto)
        if (_capturedPhoto == null) _buildCameraOverlay(),

        // Encabezado
        if (!widget.isFirstLogin)
          Positioned(
              top: MediaQuery.of(context).padding.top + 15,
              left: 5,
              right: 5,
              child: Container(
                color: Colors.transparent,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text('Completa tu registro',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryTextColor)),
                          Text('Verifica tu identidad',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppTheme.primaryTextColor))
                        ],
                      ),
                    ),
                    // Flecha atrás solo si NO es primer login
                    Positioned(
                      left: 0,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: AppTheme.primaryTextColor),
                        onPressed: () {
                          try {
                            if (mounted) {
                              Navigator.pop(context);
                            }
                          } catch (e) {
                            debugPrint('Error al volver: $e');
                          }
                        },
                      ),
                    ),
                  ],
                ),
              )),

        // Textos principal
        Positioned(
          top: MediaQuery.of(context).size.height * 0.15,
          child: Container(
            width: MediaQuery.of(context).size.width,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                Text(
                  _capturedPhoto != null
                      ? "Selfie capturada"
                      : (widget.isFirstLogin
                          ? "¡Te queremos conocer!"
                          : "Tomate una selfie"),
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                Text(
                  _capturedPhoto != null
                      ? "Verificando tu identidad..."
                      : (widget.isFirstLogin
                          ? "Ayúdanos a reconocer al usuario principal"
                          : "Se te identificará facialmente"),
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ],
            ),
          ),
        ),
        // Botón de verificación
        Positioned(
          top: MediaQuery.of(context).size.height * 0.8,
          left: 0,
          right: 0,
          child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24),
              width: double.infinity,
              child: Consumer<NewMemberScreenProvider>(
                builder: (context, screenProvider, _) {
                  return ElevatedButton(
                    onPressed:
                        screenProvider.isProcessing || _capturedPhoto != null
                            ? null
                            : _handleVerifyPressed,
                    child: screenProvider.isProcessing
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _capturedPhoto != null
                                    ? 'Verificando...'
                                    : 'Capturando...',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          )
                        : Text(
                            'Verificar',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                  );
                },
              )),
        ),
      ],
    );
  }

  /// Construye el preview de la cámara con error handling
  Widget _buildCameraPreviewContent(CameraController controller) {
    try {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize!.height,
            height: controller.value.previewSize!.width,
            child: CameraPreview(controller),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error en camera preview: $e');
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Error al mostrar cámara'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                context.read<CameraProvider>().retry();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
  }

  /// Maneja el presionar el botón verificar
  void _handleVerifyPressed() async {
    if (_isDisposed) return;

    try {
      if (!mounted) return;

      final screenProvider = _screenProvider;
      if (screenProvider.isProcessing) return;

      try {
        final cameraProvider = context.read<CameraProvider>();
        if (!cameraProvider.isReady) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cámara no está lista. Intenta de nuevo.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
          return;
        }
      } catch (e) {
        debugPrint('Error reading CameraProvider: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      screenProvider.setProcessing(true);

      // Tomar foto
      XFile? photoFile;
      try {
        final cameraProvider = context.read<CameraProvider>();
        photoFile = await cameraProvider.takePicture();
      } catch (e) {
        if (!_isDisposed && mounted) {
          try {
            screenProvider.setProcessing(false);
          } catch (_) {}

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al capturar foto: $e'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (_isDisposed || !mounted) {
        try {
          screenProvider.setProcessing(false);
        } catch (_) {}
        return;
      }

      if (photoFile == null) {
        try {
          screenProvider.setProcessing(false);
        } catch (_) {}

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al capturar foto. Intenta de nuevo.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // Validar que el archivo existe
      try {
        final imageFile = File(photoFile.path);
        if (!await imageFile.exists()) {
          if (!_isDisposed && mounted) {
            try {
              screenProvider.setProcessing(false);
            } catch (_) {}
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Archivo de foto no encontrado.'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 2),
              ),
            );
          }
          return;
        }
      } catch (e) {
        debugPrint('Error validating photo file: $e');
        if (!_isDisposed && mounted) {
          try {
            screenProvider.setProcessing(false);
          } catch (_) {}
        }
        return;
      }

      debugPrint('Foto capturada: ${photoFile.path}');

      // Guardar la foto capturada en estado
      if (mounted) {
        setState(() {
          _capturedPhoto = photoFile;
        });
      }

      // ========================================
      // PASO 1: VERIFICAR IMAGEN (AMBOS FLUJOS)
      // ========================================
      try {
        final verificationResponse = await AuthApiService.verificarImagen(
          imagenPath: File(photoFile.path),
        );

        if (!verificationResponse.isSuccess) {
          if (!_isDisposed && mounted) {
            try {
              screenProvider.setProcessing(false);
            } catch (_) {}

            // Limpiar la foto capturada debido al error
            setState(() {
              _capturedPhoto = null;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(verificationResponse.description),
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        // Verificar que detectó rostro
        final imageData = verificationResponse.data;
        if (imageData == null || !imageData.faceDetected) {
          if (!_isDisposed && mounted) {
            try {
              screenProvider.setProcessing(false);
            } catch (_) {}

            // Limpiar la foto capturada debido a que no detectó rostro
            setState(() {
              _capturedPhoto = null;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No se detectó ningún rostro. Intenta de nuevo.'),
                duration: Duration(seconds: 2),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        // =============================================
        // FLUJO 1: REGISTRO DE USUARIO (isFirstLogin=false)
        // =============================================
        if (!widget.isFirstLogin) {
          // Verificar que tenemos datos de registro
          final registrationProvider = context.read<RegistrationProvider>();

          if (registrationProvider.usuario == null) {
            if (!_isDisposed && mounted) {
              try {
                screenProvider.setProcessing(false);
              } catch (_) {}

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Datos de registro no disponibles. Intenta de nuevo.'),
                  duration: Duration(seconds: 2),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }

          // Guardar foto en provider
          registrationProvider.setFotoPerfil(File(photoFile.path));
          registrationProvider.setFaceDetected(true);

          // Registrar usuario con AuthProvider
          if (!_isDisposed && mounted) {
            final authProvider = context.read<AuthProvider>();

            final registerResponse = await authProvider.registerWithImage(
              usuario: registrationProvider.usuario!,
              contrasena: registrationProvider.contrasena!,
              nombres: registrationProvider.nombres!,
              apellidos: registrationProvider.apellidos!,
              edad: registrationProvider.edad!,
              sexo: registrationProvider.sexo!,
              fotoPerfilPath: photoFile.path,
            );

            try {
              screenProvider.setProcessing(false);
            } catch (_) {}

            if (!registerResponse.isSuccess) {
              if (mounted) {
                // Limpiar la foto capturada debido al error de registro
                setState(() {
                  _capturedPhoto = null;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(registerResponse.description),
                    duration: const Duration(seconds: 2),
                    backgroundColor: Colors.red,
                  ),
                );
              }
              return;
            }

            // Limpieza y navegación
            registrationProvider.clear();

            await Future.delayed(const Duration(milliseconds: 500));
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                (route) => false,
              );
            }
          }
        }
        // =============================================
        // FLUJO 2: AGREGAR FAMILIAR/INVITADO (isFirstLogin=true)
        // =============================================
        else {
          // Guardar foto en MemberProvider para que esté disponible en add_member_screen
          try {
            if (!_isDisposed && mounted) {
              final memberProvider = context.read<MemberProvider>();
              memberProvider.startNewMember(photoFile.path);

              try {
                screenProvider.setProcessing(false);
              } catch (_) {}

              // Navegar a add_member_screen para completar datos
              await Future.delayed(const Duration(milliseconds: 500));
              if (mounted) {
                Navigator.pushNamed(context, '/add-member');
              }
            }
          } catch (e) {
            if (!_isDisposed && mounted) {
              try {
                screenProvider.setProcessing(false);
              } catch (_) {}

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error al procesar imagen: $e'),
                  duration: const Duration(seconds: 2),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }
        }
      } catch (e) {
        debugPrint('Error durante verificación de imagen: $e');
        if (!_isDisposed && mounted) {
          try {
            screenProvider.setProcessing(false);
          } catch (_) {}

          // Limpiar la foto capturada debido al error
          setState(() {
            _capturedPhoto = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
    } catch (e) {
      debugPrint('Error no capturado en _handleVerifyPressed: $e');
      if (!_isDisposed && mounted) {
        try {
          _screenProvider.setProcessing(false);
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: ${e.toString()}'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildCameraOverlay() {
    return LayoutBuilder(
      builder: (context, constraints) {
        try {
          // Validar constraints
          if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
            debugPrint('NewMemberScreen: Constraints inválidos');
            return const SizedBox.expand();
          }

          // Calcular el radio basado en el tamaño de la pantalla
          final screenWidth = constraints.maxWidth;
          final screenHeight = constraints.maxHeight;
          final holeRadius =
              screenWidth * 0.45; // 45% del ancho de pantalla (más grande)

          return Column(
            children: [
              CustomPaint(
                painter: CameraOverlayPainter(
                  holeRadius: holeRadius,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  borderColor:
                      const Color(0xFFB565D8), // Color del borde (morado)
                  borderWidth: 6.0, // Grosor del borde
                  borderRadiusOffset:
                      4.5, // 0 = mismo tamaño, positivo = más grande, negativo = más pequeño
                  borderVerticalOffset:
                      4.5, // 0 = misma posición, positivo = abajo, negativo = arriba
                ),
              ),
            ],
          );
        } catch (e) {
          debugPrint('Error en _buildCameraOverlay: $e');
          return const SizedBox.expand();
        }
      },
    );
  }

  Widget _buildPermissionDeniedView(CameraProvider cameraProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_alt_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Permiso de cámara necesario',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Para continuar, necesitamos acceso a tu cámara. Por favor, habilita el permiso en los ajustes de tu dispositivo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                try {
                  cameraProvider.openAppSettings();
                } catch (e) {
                  debugPrint('Error abriendo configuración: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudo abrir la configuración'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.settings),
              label: const Text('Abrir Configuración'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                try {
                  cameraProvider.retry();
                } catch (e) {
                  debugPrint('Error al reintentar: $e');
                }
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoCameraView() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_off,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No hay cámara disponible',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Este dispositivo no tiene cámara disponible.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(CameraProvider cameraProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Error al iniciar cámara',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                cameraProvider.errorMessage.isNotEmpty
                    ? cameraProvider.errorMessage
                    : 'Se produjo un error inesperado al inicializar la cámara',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                try {
                  cameraProvider.retry();
                } catch (e) {
                  debugPrint('Error al reintentar: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Error al reintentar'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                try {
                  if (mounted) {
                    Navigator.pop(context);
                  }
                } catch (e) {
                  debugPrint('Error al volver: $e');
                }
              },
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter para crear overlay blanco con hueco circular
class CameraOverlayPainter extends CustomPainter {
  final double holeRadius;
  final double screenWidth;
  final double screenHeight;
  final Color overlayColor;
  final Color borderColor;
  final double borderWidth;
  final double
      borderRadiusOffset; // Offset del radio del borde: 0 = mismo tamaño, + = más grande, - = más pequeño
  final double
      borderVerticalOffset; // Offset vertical del borde: 0 = misma posición, + = abajo, - = arriba

  CameraOverlayPainter({
    required this.holeRadius,
    required this.screenWidth,
    required this.screenHeight,
    this.overlayColor = Colors.white,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadiusOffset,
    required this.borderVerticalOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    try {
      // Validar inputs
      if (screenWidth <= 0 || screenHeight <= 0 || holeRadius <= 0) {
        debugPrint(
            'CameraOverlayPainter: Valores inválidos - width: $screenWidth, height: $screenHeight, radius: $holeRadius');
        return;
      }

      // Centro del hueco (siempre centrado en la pantalla)
      final holeCenter = Offset(screenWidth / 2, screenHeight / 2);

      // Centro del círculo de color (puede moverse verticalmente)
      final borderCenter = Offset(
        screenWidth / 2,
        (screenHeight / 2) + borderVerticalOffset,
      );

      // 1. PRIMERO: Dibujar overlay blanco con hueco
      final overlayPath = Path()
        ..addRect(Rect.fromLTWH(0, 0, screenWidth, screenHeight));

      final holePath = Path()
        ..addOval(
          Rect.fromCircle(
            center: holeCenter,
            radius: holeRadius,
          ),
        );

      final finalPath = Path.combine(
        PathOperation.difference,
        overlayPath,
        holePath,
      );

      final paint = Paint()
        ..color = overlayColor
        ..style = PaintingStyle.fill;

      canvas.drawPath(finalPath, paint);

      // 2. SEGUNDO: Dibujar círculo de color RELLENO con hueco (ENCIMA del overlay)
      final circlePath = Path()
        ..addOval(
          Rect.fromCircle(
            center: borderCenter,
            radius: holeRadius + borderRadiusOffset,
          ),
        );

      // Restar el hueco del círculo morado
      final holePathForCircle = Path()
        ..addOval(
          Rect.fromCircle(
            center: holeCenter,
            radius: holeRadius,
          ),
        );

      final circleWithHole = Path.combine(
        PathOperation.difference,
        circlePath,
        holePathForCircle,
      );

      final circlePaint = Paint()
        ..color = borderColor
        ..style = PaintingStyle.fill;

      canvas.drawPath(circleWithHole, circlePaint);
    } catch (e) {
      debugPrint('Error en CameraOverlayPainter.paint: $e');
      // No hacer nada más si hay error, solo evitar crash
    }
  }

  @override
  bool shouldRepaint(covariant CameraOverlayPainter oldDelegate) {
    return oldDelegate.holeRadius != holeRadius ||
        oldDelegate.screenWidth != screenWidth ||
        oldDelegate.screenHeight != screenHeight ||
        oldDelegate.overlayColor != overlayColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.borderRadiusOffset != borderRadiusOffset ||
        oldDelegate.borderVerticalOffset != borderVerticalOffset;
  }
}
