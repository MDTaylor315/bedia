import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:intruder_alert/widgets/app_scaffold.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../utils/image_helper.dart';
import '../providers/home_provider.dart';
import '../providers/auth_provider.dart';

class AddHomeScreen extends StatefulWidget {
  const AddHomeScreen({super.key});

  @override
  State<AddHomeScreen> createState() => _AddHomeScreenState();
}

class _AddHomeScreenState extends State<AddHomeScreen> {
  File? _homeImage;
  late TextEditingController _nameController;
  late TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _locationController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AppScaffold(
          title: 'Agrega tu hogar',
          subtitle: 'Añade los primeros detalles',
          showBackButton: true,
          showActionButton: true,
          actionButtonLabel: 'Continuar',
          onActionPressed: _handleCreateHome,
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
                        if (_homeImage != null)
                          Image.file(
                            _homeImage!,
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
                            child: const Icon(Icons.image_outlined,
                                color: Color(0xFF8E62D0)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Formulario
              Text(
                '¿Cómo deseas llamar a tu hogar?',
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(color: AppTheme.primaryTextColor),
              ),
              const SizedBox(height: 10),
              _buildTextField(_nameController, 'Ejm: Casa de campo', context),
              const SizedBox(height: 15),
              Text(
                'Dónde esta ubicado tu hogar',
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(color: AppTheme.primaryTextColor),
              ),
              const SizedBox(height: 10),
              _buildTextField(
                  _locationController, 'Ejm: Calle Ghost 23', context),
            ],
          ),
        ),
        // Overlay de carga mientras se crea el hogar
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
                      'Guardando tu hogar...',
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

  Future<void> _pickImage() async {
    debugPrint('[AddHomeScreen] _pickImage() iniciado...');
    final File? selectedImage = await ImageHelper.pickImageFromCameraOrGallery(
      context,
      cropToHorizontal: true,
    );

    debugPrint('[AddHomeScreen] _pickImage() retornó: ${selectedImage?.path}');
    if (selectedImage != null) {
      debugPrint('[AddHomeScreen] setState() actualizando _homeImage...');
      setState(() {
        _homeImage = selectedImage;
      });
      debugPrint('[AddHomeScreen] _homeImage actualizado: ${_homeImage?.path}');
    } else {
      debugPrint('[AddHomeScreen] selectedImage es null');
    }
  }

  Widget _buildTextField(
      TextEditingController controller, String hint, BuildContext context) {
    return TextField(
      controller: controller,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1),
        ),
      ),
    );
  }

  Future<void> _handleCreateHome() async {
    // Validar que los campos estén llenos
    if (_nameController.text.isEmpty ||
        _locationController.text.isEmpty ||
        _homeImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, completa todos los campos'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Obtener datos del usuario del AuthProvider
    final authProvider = context.read<AuthProvider>();
    final idUsuario = authProvider.usuario?.idUsuario;
    final token = authProvider.accessToken;

    if (idUsuario == null || token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Usuario no autenticado'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Crear el hogar usando la API
    final homeProvider = context.read<HomeProvider>();
    final success = await homeProvider.createHome(
      nombre: _nameController.text,
      direccion: _locationController.text,
      imagenPath: _homeImage!.path,
      idUsuario: idUsuario,
      token: token,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Hogar creado exitosamente!'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(homeProvider.error ?? 'Error al crear el hogar'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
