import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../widgets/app_scaffold.dart';
import '../providers/member_provider.dart';
import '../providers/home_provider.dart';
import '../providers/auth_provider.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  late TextEditingController _nameController;
  late TextEditingController _accessTypeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _accessTypeController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _accessTypeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Agrega un miembro o invitado',
      subtitle: 'Añade los primeros detalles',
      showBackButton: true,
      showActionButton: true,
      actionButtonLabel: 'Guardar',
      onActionPressed: () => _handleSave(),
      child: Consumer<MemberProvider>(
        builder: (context, memberProvider, _) {
          final currentMember = memberProvider.currentMember;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarjeta de Imagen del Miembro
              Container(
                width: double.infinity,
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: const Color(0xFF8E62D0), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(23),
                  child: currentMember != null
                      ? File(currentMember.photoPath).existsSync()
                          ? Image.file(
                              File(currentMember.photoPath),
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child:
                                    Icon(Icons.image_not_supported, size: 80),
                              ),
                            )
                      : Image.network(
                          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=1000&auto=format&fit=crop',
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(height: 25),

              // Formulario
              Text(
                '¿Qué tipo de acceso tiene al hogar?',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.primaryTextColor,
                    ),
              ),
              const SizedBox(height: 5),
              _buildAccessTypeField(context),
              const SizedBox(height: 15),
              Text(
                '¿Cómo se llama?',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.primaryTextColor,
                    ),
              ),
              const SizedBox(height: 5),
              _buildTextField(_nameController, 'Ejm: Jean Franko', context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAccessTypeField(BuildContext context) {
    final accessTypes = ['Familiar', 'Invitado'];

    return DropdownButtonFormField<String>(
      value: _accessTypeController.text.isEmpty
          ? null
          : _accessTypeController.text,
      hint: Text('Selecciona tipo de acceso'),
      items: accessTypes.map((type) {
        return DropdownMenuItem<String>(
          value: type,
          child: Text(type),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _accessTypeController.text = value ?? '';
        });
      },
      style: Theme.of(context)
          .textTheme
          .displaySmall
          ?.copyWith(fontSize: 13, color: Colors.black),
      decoration: InputDecoration(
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

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    BuildContext context,
  ) {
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

  void _handleSave() {
    if (_accessTypeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona el tipo de acceso'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa el nombre'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Mostrar loading dialog
    _showLoadingDialog();

    try {
      final memberProvider = context.read<MemberProvider>();
      final homeProvider = context.read<HomeProvider>();
      final authProvider = context.read<AuthProvider>();

      // Obtener datos del miembro actual (contiene la foto)
      final currentMember = memberProvider.currentMember;
      if (currentMember == null) {
        _hideLoadingDialog();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: datos del miembro no disponibles'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // Actualizar miembro localmente
      memberProvider.updateCurrentMember(
        name: _nameController.text,
        accessType: _accessTypeController.text,
      );

      // Obtener datos del usuario autenticado
      final usuario = authProvider.usuario;
      final token = authProvider.accessToken;

      if (usuario == null || token == null) {
        _hideLoadingDialog();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: datos de autenticación no disponibles'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // Obtener el hogar actual
      final currentHome = homeProvider.currentHome;
      if (currentHome == null) {
        _hideLoadingDialog();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: el hogar no está seleccionado'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // Validar que el archivo de foto existe
      final photoFile = File(currentMember.photoPath);
      if (!photoFile.existsSync()) {
        _hideLoadingDialog();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: el archivo de foto no existe'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // Preparar datos para enviar a la API
      // El tipoInvitado debe ser "FAMILIAR" o "INVITADO" en MAYÚSCULAS
      final tipoInvitado =
          _accessTypeController.text.toUpperCase(); // FAMILIAR o INVITADO

      // Llamar a la API para crear el invitado/familiar
      homeProvider
          .createGuest(
        idHogar: currentHome.idHogar,
        idUsuario: usuario.idUsuario,
        nombre: _nameController.text,
        apellido:
            usuario.persona.apellidos, // Usar apellido del usuario autenticado
        dni: '', // TODO: Agregar campo de DNI si es necesario
        tipoInvitado: tipoInvitado, // FAMILIAR o INVITADO en MAYÚSCULAS
        token: token,
      )
          .then((success) {
        _hideLoadingDialog();

        if (success) {
          // Limpiar datos locales
          memberProvider.saveMemberSuccess(memberProvider.currentMember!);

          // Recargar la lista de invitados
          homeProvider.loadGuests(
            idHogar: currentHome.idHogar,
            token: token,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Miembro agregado correctamente!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          // Regresar a home_monitoring_screen
          Navigator.pop(context); // Cierra add_member_screen
          Navigator.pop(context); // Cierra new_member_screen
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Error: ${homeProvider.error ?? "Error desconocido"}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }).catchError((error) {
        _hideLoadingDialog();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: ${error.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      });
    } catch (e) {
      _hideLoadingDialog();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false, // Prevenir cerrar con back button
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8E62D0)),
                ),
                const SizedBox(height: 20),
                Text(
                  'Guardando miembro...',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.black87,
                        fontSize: 14,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _hideLoadingDialog() {
    if (mounted) {
      Navigator.of(context).pop(); // Cierra el dialog
    }
  }
}
