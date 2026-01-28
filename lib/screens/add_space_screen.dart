import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../widgets/app_scaffold.dart';
import '../utils/image_helper.dart';
import '../providers/home_provider.dart';
import '../providers/auth_provider.dart';

class AddSpaceScreen extends StatefulWidget {
  const AddSpaceScreen({super.key});

  @override
  State<AddSpaceScreen> createState() => _AddSpaceScreenState();
}

class _AddSpaceScreenState extends State<AddSpaceScreen> {
  File? _spaceImage;
  late TextEditingController _spaceNameController;
  late TextEditingController _camerasCountController;
  List<TextEditingController> _streamUrlControllers = [];
  int _cameraCount = 0;

  @override
  void initState() {
    super.initState();
    _spaceNameController = TextEditingController();
    _camerasCountController = TextEditingController();
  }

  @override
  void dispose() {
    _spaceNameController.dispose();
    _camerasCountController.dispose();
    for (var controller in _streamUrlControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateCameraCount(String value) {
    int newCount = int.tryParse(value) ?? 0;

    if (newCount > _cameraCount) {
      // Agregar nuevos controllers
      for (int i = _cameraCount; i < newCount; i++) {
        _streamUrlControllers.add(TextEditingController());
      }
    } else if (newCount < _cameraCount) {
      // Remover controllers sobrantes
      for (int i = newCount; i < _cameraCount; i++) {
        _streamUrlControllers[i].dispose();
      }
      _streamUrlControllers.removeRange(newCount, _cameraCount);
    }

    setState(() {
      _cameraCount = newCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AppScaffold(
          title: 'Agrega un espacio',
          subtitle: 'Añade los primeros detalles',
          showBackButton: true,
          showActionButton: true,
          actionButtonLabel: 'Guardar',
          onActionPressed: _handleCreateSpace,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarjeta de Imagen
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_spaceImage != null)
                          Image.file(
                            _spaceImage!,
                            fit: BoxFit.cover,
                          )
                        else
                          Container(
                            color: Colors.grey[300],
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image_not_supported,
                                    size: 60, color: Colors.grey),
                                SizedBox(height: 10),
                                Text('Toca para añadir una foto',
                                    style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          ),
                        Positioned(
                          top: 15,
                          right: 15,
                          child: CircleAvatar(
                            backgroundColor: Colors.white.withOpacity(0.9),
                            child: const Icon(
                              Icons.sensors,
                              color: Color(0xFF8E62D0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Formulario
              Text(
                '¿Cómo deseas llamar a este espacio?',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.primaryTextColor,
                    ),
              ),
              const SizedBox(height: 5),
              _buildTextField('Ejm: Cocina', context, _spaceNameController),
              const SizedBox(height: 15),

              Text(
                '¿Con cuántas cámaras cuenta este espacio?',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.primaryTextColor,
                    ),
              ),
              const SizedBox(height: 5),
              _buildTextField('Ejm: 2', context, _camerasCountController,
                  isNumber: true, onChanged: _updateCameraCount),

              // Stream URLs - mostrar solo si hay cámaras
              if (_cameraCount > 0) ...[
                const SizedBox(height: 25),
                Text(
                  'URLs de stream de las cámaras',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.primaryTextColor,
                      ),
                ),
                const SizedBox(height: 10),
                ..._buildStreamUrlFields(context),
              ],
            ],
          ),
        ),
        // Overlay de carga mientras se crea el espacio
        Consumer<HomeProvider>(
          builder: (context, homeProvider, _) {
            if (!homeProvider.isLoading) {
              return const SizedBox.shrink();
            }
            return Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Guardando espacio...',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  List<Widget> _buildStreamUrlFields(BuildContext context) {
    List<Widget> fields = [];

    for (int i = 0; i < _cameraCount; i++) {
      fields.addAll([
        Text(
          'Cámara ${i + 1}',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppTheme.primaryTextColor,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 5),
        _buildTextField(
          'Ejm: rtsp://192.168.1.100:554/stream',
          context,
          _streamUrlControllers[i],
        ),
        const SizedBox(height: 12),
      ]);
    }

    return fields;
  }

  Widget _buildTextField(
    String hint,
    BuildContext context,
    TextEditingController controller, {
    bool isNumber = false,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      onChanged: onChanged,
      style: Theme.of(context)
          .textTheme
          .displaySmall
          ?.copyWith(fontSize: 13, color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF8E62D0), width: 2),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final File? selectedImage = await ImageHelper.pickImageFromCameraOrGallery(
      context,
      cropToHorizontal: true,
    );

    if (selectedImage != null) {
      setState(() {
        _spaceImage = selectedImage;
      });
    }
  }

  Future<void> _handleCreateSpace() async {
    // Validar todos los campos obligatorios
    if (_spaceNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, ingresa el nombre del espacio'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Obtener el home actual y token
    final homeProvider = context.read<HomeProvider>();
    final authProvider = context.read<AuthProvider>();

    if (homeProvider.currentHome == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecciona un hogar primero'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (authProvider.accessToken == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No autenticado. Por favor, inicia sesión'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Crear el espacio mediante API
    final success = await homeProvider.createSpace(
      idHogar: homeProvider.currentHome!.idHogar,
      nombre: _spaceNameController.text,
      token: authProvider.accessToken!,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Espacio creado exitosamente'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(homeProvider.error ?? 'Error al crear el espacio'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
