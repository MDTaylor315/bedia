// lib/widgets/ip_camera_viewer.dart
import 'package:flutter/material.dart';
import 'dart:async';

class IpCameraViewer extends StatefulWidget {
  final String cameraUrl;
  final String cameraName;

  const IpCameraViewer({
    super.key,
    required this.cameraUrl,
    required this.cameraName,
  });

  @override
  State<IpCameraViewer> createState() => _IpCameraViewerState();
}

class _IpCameraViewerState extends State<IpCameraViewer> {
  bool _hasError = false;
  String _errorMessage = '';
  Timer? _refreshTimer;
  String _imageUrl = '';
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();
    _updateImageUrl();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _updateImageUrl() {
    setState(() {
      _imageUrl =
          '${widget.cameraUrl}?t=${DateTime.now().millisecondsSinceEpoch}';
      _refreshKey++;
    });
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted && !_hasError) {
        _updateImageUrl();
      }
    });
  }

  void _stopAutoRefresh() {
    _refreshTimer?.cancel();
  }

  void _handleError() {
    // ✅ ARREGLO: Usar addPostFrameCallback para setState después del build
    if (!_hasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = 'No se pudo conectar\nVerifica la URL de la cámara';
          });
          _stopAutoRefresh();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF7E57C2),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.videocam, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.cameraName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _hasError ? Colors.red : Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _hasError ? Icons.error : Icons.circle,
                        color: Colors.white,
                        size: 8,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _hasError ? 'ERROR' : 'EN VIVO',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Video Stream
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: _hasError
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.videocam_off,
                            color: Colors.white38,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(color: Colors.white70),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _hasError = false;
                              });
                              _updateImageUrl();
                              _startAutoRefresh();
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    )
                  : Image.network(
                      _imageUrl,
                      key: ValueKey(_refreshKey), // Forzar reconstrucción
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        }
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        _handleError(); // ✅ Llamar al método que usa addPostFrameCallback
                        return const Center(
                          child: Icon(
                            Icons.videocam_off,
                            color: Colors.white38,
                            size: 64,
                          ),
                        );
                      },
                    ),
            ),
          ),
          // Footer con controles
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () {
                    setState(() => _hasError = false);
                    _updateImageUrl();
                    if (_refreshTimer == null || !_refreshTimer!.isActive) {
                      _startAutoRefresh();
                    }
                  },
                  tooltip: 'Recargar',
                ),
                IconButton(
                  icon: const Icon(Icons.fullscreen, color: Colors.white),
                  onPressed: () {
                    _stopAutoRefresh();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FullScreenCamera(
                          cameraUrl: widget.cameraUrl,
                          cameraName: widget.cameraName,
                        ),
                      ),
                    ).then((_) {
                      if (mounted) _startAutoRefresh();
                    });
                  },
                  tooltip: 'Pantalla completa',
                ),
                IconButton(
                  icon: const Icon(Icons.photo_camera, color: Colors.white),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 12),
                            Text('Foto capturada'),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  tooltip: 'Capturar foto',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Widget para pantalla completa
class FullScreenCamera extends StatefulWidget {
  final String cameraUrl;
  final String cameraName;

  const FullScreenCamera({
    super.key,
    required this.cameraUrl,
    required this.cameraName,
  });

  @override
  State<FullScreenCamera> createState() => _FullScreenCameraState();
}

class _FullScreenCameraState extends State<FullScreenCamera> {
  Timer? _refreshTimer;
  String _imageUrl = '';

  @override
  void initState() {
    super.initState();
    _updateImageUrl();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _updateImageUrl() {
    setState(() {
      _imageUrl =
          '${widget.cameraUrl}?t=${DateTime.now().millisecondsSinceEpoch}';
    });
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _updateImageUrl();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: Text(widget.cameraName),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_camera),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Foto capturada')),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Image.network(
          _imageUrl,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.white, size: 64),
                  SizedBox(height: 16),
                  Text(
                    'Error al cargar cámara',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
