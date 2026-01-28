// lib/screens/cameras_screen.dart
import 'package:flutter/material.dart';
import 'package:intruder_alert/models/camera_model.dart';
import '../widgets/ip_camera_viewer.dart';

class CamerasScreen extends StatefulWidget {
  const CamerasScreen({super.key});

  @override
  State<CamerasScreen> createState() => _CamerasScreenState();
}

class _CamerasScreenState extends State<CamerasScreen> {
  // ✅ Lista de cámaras manejada por el estado
  final List<Camera> _cameras = [
    Camera(
      name: 'Cámara 1 - Jackson Hole, Wyoming',
      url: 'http://158.58.130.148:80/mjpg/video.mjpg',
    ),
    Camera(
      name: 'Cámara 2 - Times Square (IP)',
      url: 'http://207.251.86.238/cctv7.jpg',
    ),
    Camera(
      name: 'Cámara 3 - Zermatt (Matterhorn)',
      url: 'https://roundshot.com/xml_1/internet/en/cam/PICT0094.jpg',
    ),
    Camera(
      name: 'Cámara 4 - Venecia (Rialto Stream)',
      url: 'http://85.46.64.147/axis-cgi/mjpg/video.cgi?resolution=320x240',
    ),
    Camera(
      name: 'Cámara 5 - Venecia (Snapshot)',
      url: 'https://webcam.prontoweb.it/img/venezia_hd.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Cámaras de Seguridad',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF7E57C2)),
            onPressed: () {
              _showAddCameraDialog(context);
            },
          ),
        ],
      ),
      // ✅ Body dinámico con ListView.builder
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _cameras.length,
        itemBuilder: (context, index) {
          final camera = _cameras[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: IpCameraViewer(
              cameraUrl: camera.url,
              cameraName: camera.name,
            ),
          );
        },
      ),
    );
  }

  // ✅ Función de diálogo actualizada
  void _showAddCameraDialog(BuildContext context) {
    final nameController = TextEditingController();
    final urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Agregar Cámara'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre de la cámara',
                hintText: 'Ej: Cámara Principal',
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'URL de la cámara',
                hintText: 'http://192.168.1.100:8080/shot.jpg',
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡 Consejo:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Para usar tu celular como cámara, instala "IP Webcam" y usa:\nhttp://TU_IP:8080/shot.jpg',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text;
              final url = urlController.text;

              if (name.isNotEmpty && url.isNotEmpty) {
                // ✅ Lógica para agregar la cámara al estado
                final newCamera = Camera(name: name, url: url);
                setState(() {
                  _cameras.add(newCamera);
                });

                Navigator.pop(context); // Cierra el diálogo
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Cámara "$name" agregada'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }
}
