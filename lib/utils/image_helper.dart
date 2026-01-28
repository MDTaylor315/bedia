import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../theme/app_theme.dart';

class ImageHelper {
  static final ImagePicker _picker = ImagePicker();

  /// Abre un diálogo para que el usuario elija entre cámara o galería
  static Future<File?> pickImageFromCameraOrGallery(
    BuildContext context, {
    bool cropToHorizontal = true,
  }) async {
    debugPrint('[ImageHelper] Abriendo selector de imagen...');
    final File? selectedFile = await showModalBottomSheet<File?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _ImagePickerModal(
          cropToHorizontal: cropToHorizontal,
        );
      },
    );

    debugPrint(
        '[ImageHelper] Archivo seleccionado retornado: ${selectedFile?.path}');
    return selectedFile;
  }

  /// Captura foto desde la cámara
  static Future<File?> _captureFromCamera(bool cropToHorizontal) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );

      if (photo != null) {
        File imageFile = File(photo.path);
        if (cropToHorizontal) {
          imageFile = await _cropToHorizontal(imageFile);
        }
        return imageFile;
      }
    } catch (e) {
      debugPrint('Error al capturar foto: $e');
    }
    return null;
  }

  /// Selecciona foto desde la galería
  static Future<File?> _pickFromGallery(bool cropToHorizontal) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
      );

      if (photo != null) {
        File imageFile = File(photo.path);
        if (cropToHorizontal) {
          imageFile = await _cropToHorizontal(imageFile);
        }
        return imageFile;
      }
    } catch (e) {
      debugPrint('Error al elegir foto de galería: $e');
    }
    return null;
  }

  /// Recorta la imagen de vertical a horizontal (center crop) en un hilo separado
  static Future<File> _cropToHorizontal(File imageFile) async {
    try {
      debugPrint('[ImageHelper] Iniciando crop de imagen en background...');

      // Procesar la imagen en un hilo separado para no bloquear la UI
      final processedImageBytes = await compute(
        _processImageInBackground,
        imageFile.path,
      );

      // Guardar los bytes procesados
      await imageFile.writeAsBytes(processedImageBytes);
      debugPrint('[ImageHelper] Imagen procesada y guardada');
      return imageFile;
    } catch (e) {
      debugPrint('Error al recortar imagen: $e');
      return imageFile; // Devolver original si hay error
    }
  }

  /// Función estática que procesa la imagen en un hilo separado (no puede usar contexto)
  static List<int> _processImageInBackground(String imagePath) {
    try {
      debugPrint('[ImageHelper-BG] Leyendo imagen...');
      final imageFile = File(imagePath);
      final imageBytes = imageFile.readAsBytesSync();
      var originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        debugPrint('[ImageHelper-BG] No se pudo decodificar la imagen');
        return imageBytes;
      }

      int width = originalImage.width;
      int height = originalImage.height;
      debugPrint(
          '[ImageHelper-BG] Tamaño original: ${width}x$height, Bytes: ${imageBytes.length}');

      // Si ya es horizontal o aproximadamente cuadrada, devolver sin cambios
      if (width >= height) {
        debugPrint('[ImageHelper-BG] Imagen ya es horizontal');
        return imageBytes;
      }

      // Reducir el tamaño si es muy grande para acelerar el procesamiento
      if (height > 1200) {
        debugPrint('[ImageHelper-BG] Redimensionando imagen grande...');
        originalImage = img.copyResize(originalImage,
            height: 1200, interpolation: img.Interpolation.linear);
        width = originalImage.width;
        height = originalImage.height;
        debugPrint('[ImageHelper-BG] Nuevo tamaño: ${width}x$height');
      }

      // Calcular dimensiones para crop: usar la altura como nueva dimensión
      int newSize = height;

      // Calcular offset para centrar el recorte horizontalmente
      int offsetX = (width - newSize) ~/ 2;
      if (offsetX < 0) offsetX = 0;

      // Recortar la imagen
      debugPrint('[ImageHelper-BG] Recortando de $offsetX...');
      final croppedImage = img.copyCrop(
        originalImage,
        x: offsetX,
        y: 0,
        width: newSize,
        height: newSize,
      );

      // Codificar la imagen recortada con compresión optimizada
      debugPrint('[ImageHelper-BG] Codificando imagen...');
      final croppedBytes = img.encodeJpg(croppedImage, quality: 80);

      debugPrint(
          '[ImageHelper-BG] Imagen recortada de ${width}x$height a ${newSize}x$newSize. Bytes finales: ${croppedBytes.length}');
      return croppedBytes;
    } catch (e) {
      debugPrint('[ImageHelper-BG] Error: $e');
      return [];
    }
  }

  /// Recorta una imagen a horizontal (si es necesario) sin usar ImageHelper
  static Future<File> cropImageToHorizontal(File imageFile) async {
    return _cropToHorizontal(imageFile);
  }
}

/// Widget modal para seleccionar imagen de cámara o galería con estado de carga
class _ImagePickerModal extends StatefulWidget {
  final bool cropToHorizontal;

  const _ImagePickerModal({
    required this.cropToHorizontal,
  });

  @override
  State<_ImagePickerModal> createState() => _ImagePickerModalState();
}

class _ImagePickerModalState extends State<_ImagePickerModal> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Selecciona una imagen',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: const Text('Tomar foto'),
                enabled: !isLoading,
                onTap: isLoading
                    ? null
                    : () async {
                        debugPrint(
                            '[ImageHelper] Usuario seleccionó cámara...');
                        setState(() {
                          isLoading = true;
                        });
                        final File? capturedImage =
                            await ImageHelper._captureFromCamera(
                                widget.cropToHorizontal);
                        debugPrint(
                            '[ImageHelper] Imagen capturada: ${capturedImage?.path}');
                        if (mounted) {
                          Navigator.pop(context, capturedImage);
                        }
                      },
              ),
              ListTile(
                leading: const Icon(Icons.image, color: Colors.green),
                title: const Text('Elegir de galería'),
                enabled: !isLoading,
                onTap: isLoading
                    ? null
                    : () async {
                        debugPrint(
                            '[ImageHelper] Usuario seleccionó galería...');
                        setState(() {
                          isLoading = true;
                        });
                        final File? galleryImage =
                            await ImageHelper._pickFromGallery(
                                widget.cropToHorizontal);
                        debugPrint(
                            '[ImageHelper] Imagen de galería: ${galleryImage?.path}');
                        if (mounted) {
                          Navigator.pop(context, galleryImage);
                        }
                      },
              ),
            ],
          ),
        ),
        // Overlay de carga
        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.3),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Procesando imagen...',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
