import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:convert';
import '../widgets/app_scaffold.dart';
import '../providers/member_provider.dart';
import '../providers/home_provider.dart';
import '../providers/auth_provider.dart';
import '../models/home_model.dart';
import 'camera_view_screen.dart';

class HomeMonitoringScreen extends StatefulWidget {
  const HomeMonitoringScreen({super.key});

  @override
  State<HomeMonitoringScreen> createState() => _HomeMonitoringScreenState();
}

class _HomeMonitoringScreenState extends State<HomeMonitoringScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar invitados cuando se abre la pantalla
    // Usar addPostFrameCallback para evitar setState durante build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGuests();
    });
  }

  Future<void> _loadGuests() async {
    try {
      final homeProvider = context.read<HomeProvider>();
      final authProvider = context.read<AuthProvider>();
      final token = authProvider.accessToken;

      if (homeProvider.currentHome != null && token != null) {
        await homeProvider.loadGuests(
          idHogar: homeProvider.currentHome!.idHogar,
          token: token,
        );
      }
    } catch (e) {
      debugPrint('Error loading guests: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Contenido principal
        AppScaffold(
          title: 'Monitoreo del hogar',
          subtitle: 'Un vistazo a lo que sucede',
          showBackButton: true,
          showActionButton: false,
          child: Consumer<HomeProvider>(
            builder: (context, homeProvider, _) {
              return Column(
                children: [
                  const SizedBox(height: 30),

                  // Si hay hogares, mostrar el seleccionado o el primero
                  if (homeProvider.homes.isNotEmpty)
                    _buildHomeSummaryCard(context, homeProvider.homes.first)
                  else
                    _buildEmptyHomesCard(context),

                  const SizedBox(height: 30),

                  // 2. Sección: Tus espacios
                  if (homeProvider.homes.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          'Tus espacios',
                          homeProvider.currentHomeSpaces.length.toString(),
                          context,
                        ),
                        const SizedBox(height: 15),
                        if (homeProvider.currentHomeSpaces.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 20, horizontal: 15),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Center(
                              child: Text(
                                'No hay espacios aún',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          ...homeProvider.currentHomeSpaces.map(
                            (space) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildSpaceWithCameras(
                                context,
                                space,
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                        _buildOutlinedButton(
                          'Añadir espacios',
                          () => Navigator.pushNamed(context, '/add-space'),
                          context,
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),

                  // 3. Sección: Mis miembros e invitados
                  Consumer2<MemberProvider, HomeProvider>(
                    builder: (context, memberProvider, homeProvider, _) {
                      // Contar miembros locales + invitados del servidor
                      final memberCount = memberProvider.members.length +
                          homeProvider.guests.length;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            'Mis miembros e invitados',
                            memberCount.toString(),
                            context,
                          ),
                          const SizedBox(height: 15),
                          if (memberProvider.members.isEmpty &&
                              homeProvider.guests.isEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 20, horizontal: 15),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  'No hay miembros aún',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(color: Colors.grey),
                                ),
                              ),
                            )
                          else
                            Column(
                              children: [
                                // Mostrar miembros locales
                                ...memberProvider.members.map(
                                  (member) => _buildMemberItem(
                                    context,
                                    member.name,
                                    member.accessType,
                                    member.photoPath,
                                  ),
                                ),
                                // Mostrar invitados del servidor
                                ...homeProvider.guests.map(
                                  (guest) => _buildMemberItem(
                                    context,
                                    guest.nombre,
                                    guest.tipoInvitado,
                                    '', // Los invitados pueden no tener foto local
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 10),
                          _buildOutlinedButton(
                            'Añadir miembros o invitados',
                            () => Navigator.pushNamed(context, '/new-member'),
                            context,
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),

        // Overlay de carga mientras se guarda hogar
        Consumer<HomeProvider>(
          builder: (context, homeProvider, _) {
            if (!homeProvider.isLoading) {
              return const SizedBox.shrink();
            }
            return Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primaryColor,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- WIDGETS DE APOYO ---

  Widget _buildHomeSummaryCard(BuildContext context, dynamic home) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildImageWithLoader(home.imagenUrl, 80, 60),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  home.nombre ?? 'Sin nombre',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.primaryTextColor,
                      fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  home.direccion ?? 'Dirección no disponible',
                  style: Theme.of(context).textTheme.displaySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHomesCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.home_outlined, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 15),
            Text(
              'No tienes hogares registrados',
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget que muestra imagen con circular progress indicator mientras carga
  Widget _buildImageWithLoader(String? imagePath, double width, double height) {
    if (imagePath == null || imagePath.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: Colors.grey[300],
        child: const Center(
          child: Icon(Icons.image_not_supported, color: Colors.grey),
        ),
      );
    }

    // Si es base64 (comienza con /9j/ o iVBO para JPEG o PNG)
    if (imagePath.startsWith('/9j/') || imagePath.startsWith('iVBO')) {
      try {
        final imageBytes = base64Decode(imagePath);
        return Image.memory(
          imageBytes,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: width,
              height: height,
              color: Colors.grey[300],
              child: const Center(
                child: Icon(Icons.broken_image, color: Colors.grey),
              ),
            );
          },
        );
      } catch (e) {
        debugPrint('Error decodificando base64: $e');
        return Container(
          width: width,
          height: height,
          color: Colors.grey[300],
          child: const Center(
            child: Icon(Icons.error, color: Colors.red),
          ),
        );
      }
    }

    // Si es URL de red
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: Colors.grey[200],
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: const Center(
              child: Icon(Icons.broken_image, color: Colors.grey),
            ),
          );
        },
      );
    }

    // Si es ruta local
    return Image.file(
      File(imagePath),
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: Colors.grey[300],
          child: const Center(
            child: Icon(Icons.image_not_supported, color: Colors.grey),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, String count, BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppTheme.primaryTextColor,
                )),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(5)),
          child: Text(count,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ),
      ],
    );
  }

  // Widget que muestra un espacio con sus cámaras
  Widget _buildSpaceWithCameras(BuildContext context, Space space) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado del espacio
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.room,
                      color: AppTheme.primaryColor,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        space.nombre,
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryTextColor,
                                ),
                      ),
                      Text(
                        '${space.camaras.length} cámara${space.camaras.length != 1 ? 's' : ''}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Lista de cámaras
          if (space.camaras.isNotEmpty)
            Column(
              children: [
                const Divider(height: 1, color: Color(0xFFF0F0F0)),
                ...space.camaras.map(
                  (camera) => GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CameraViewScreen(
                            camera: camera,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.videocam,
                                color: Colors.blue,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  camera.nombre,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                                Text(
                                  'Toca para ver stream',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.grey,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  'Sin cámaras en este espacio',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Tarjeta de Miembro con INTERACCIÓN
  Widget _buildMemberItem(
      BuildContext context, String name, String role, String imageUrl) {
    return GestureDetector(
      onTap: () => _showMemberOptions(context, name),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundImage: _getImageProvider(imageUrl),
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.primaryTextColor,
                        fontWeight: FontWeight.w600)),
                Text('Tipo de acceso: $role',
                    style: Theme.of(context).textTheme.displaySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Retorna el provider de imagen correcto (local o network)
  ImageProvider _getImageProvider(String imagePath) {
    try {
      // Si comienza con http, es una URL de red
      if (imagePath.startsWith('http')) {
        return NetworkImage(imagePath);
      }
      // Si no, es una ruta local
      return FileImage(File(imagePath));
    } catch (e) {
      debugPrint('Error loading image: $e');
      // Fallback a una imagen de red
      return NetworkImage(
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=1000&auto=format&fit=crop');
    }
  }

  // MENÚ DE OPCIONES (EDITAR / ELIMINAR)
  void _showMemberOptions(BuildContext context, String name) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Editar miembro'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Eliminar miembro'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOutlinedButton(
      String label, VoidCallback onPressed, BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            color: AppTheme.primaryColor,
            width: 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
