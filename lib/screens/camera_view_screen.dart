import 'package:flutter/material.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../models/home_model.dart';
import '../providers/camera_stream_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class CameraViewScreen extends StatefulWidget {
  final Camera camera;

  const CameraViewScreen({
    super.key,
    required this.camera,
  });

  @override
  State<CameraViewScreen> createState() => _CameraViewScreenState();
}

class _CameraViewScreenState extends State<CameraViewScreen> {
  late VlcPlayerController _vlcPlayerController;
  bool _isPlayerReady = false;
  late CameraStreamProvider _cameraStreamProvider;

  @override
  void initState() {
    super.initState();
    // Guardar referencia al provider para usar en dispose sin context
    _cameraStreamProvider = Provider.of<CameraStreamProvider>(
      context,
      listen: false,
    );
    _initializePlayer();
    // Usar addPostFrameCallback para evitar setState durante build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCameraStream();
    });
  }

  /// Inicializar el controlador de VLC
  void _initializePlayer() {
    _vlcPlayerController = VlcPlayerController.network(
      widget.camera.urlStream,
      autoPlay: true,
      options: VlcPlayerOptions(
        advanced: VlcAdvancedOptions([
          VlcAdvancedOptions.networkCaching(5000),
        ]),
      ),
    );

    _vlcPlayerController.addListener(_onPlayerStateChanged);
  }

  /// Escuchar cambios en el estado del player
  void _onPlayerStateChanged() {
    if (!mounted) return;

    if (_vlcPlayerController.value.isInitialized && !_isPlayerReady) {
      setState(() {
        _isPlayerReady = true;
      });
      debugPrint('🎬 Player inicializado para ${widget.camera.nombre}');
    }
  }

  /// Iniciar el streaming y el polling de incidencias
  void _startCameraStream() {
    final authProvider = context.read<AuthProvider>();
    final cameraStreamProvider = context.read<CameraStreamProvider>();
    final token = authProvider.accessToken;

    if (token != null) {
      cameraStreamProvider.startStreamingCamera(
        camera: widget.camera,
        token: token,
      );
    }
  }

  @override
  void dispose() {
    // No usar context aquí - usar la referencia guardada en initState
    _cameraStreamProvider.stopStreaming();
    _vlcPlayerController.removeListener(_onPlayerStateChanged);
    _vlcPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Usar referencia guardada, no context.read
        _cameraStreamProvider.stopStreaming();
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(
            widget.camera.nombre,
            style: const TextStyle(color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              // Usar referencia guardada, no context.read
              _cameraStreamProvider.stopStreaming();
              Navigator.pop(context);
            },
          ),
        ),
        body: Column(
          children: [
            // Video Stream
            Expanded(
              flex: 3,
              child: _buildVideoPlayer(),
            ),
            // Incidencias Panel
            Expanded(
              flex: 1,
              child: _buildIncidentsPanel(),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget para mostrar el video
  Widget _buildVideoPlayer() {
    return Container(
      color: Colors.black,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VlcPlayer(
            controller: _vlcPlayerController,
            aspectRatio: 16 / 9,
            placeholder: const Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              ),
            ),
          ),
          if (!_isPlayerReady)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Conectando...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Widget para mostrar el panel de incidencias
  Widget _buildIncidentsPanel() {
    return Consumer<CameraStreamProvider>(
      builder: (context, cameraStreamProvider, _) {
        return Container(
          color: const Color(0xFF1A1A1A),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Incidencias en vivo',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${cameraStreamProvider.incidents.length}',
                          style: const TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: cameraStreamProvider.incidents.isEmpty
                    ? const Center(
                        child: Text(
                          'Sin incidencias detectadas',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: cameraStreamProvider.incidents.length,
                        itemBuilder: (context, index) {
                          final incident =
                              cameraStreamProvider.incidents[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                border: Border.all(
                                  color: Colors.red.withOpacity(0.3),
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  // Miniatura de imagen base64
                                  if (incident.urlEvidencia != null &&
                                      incident.urlEvidencia!.isNotEmpty)
                                    Container(
                                      width: 50,
                                      height: 50,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        image: DecorationImage(
                                          image: MemoryImage(
                                            base64Decode(
                                                incident.urlEvidencia!),
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  // Fecha y estado
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          incident.createdAt != null
                                              ? '🕐 ${incident.createdAt!.toString().substring(0, 19)}'
                                              : '⏰ Fecha desconocida',
                                          style: const TextStyle(
                                            color: Colors.orangeAccent,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Estado: ${incident.estado}',
                                          style: const TextStyle(
                                            color: Colors.orange,
                                            fontSize: 9,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
