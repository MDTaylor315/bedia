import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';

class CameraMonitoringScreen extends StatelessWidget {
  const CameraMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Simulamos una lista de alertas. Cambia a lista vacía [] para ver el estado "No hay alertas"
    final List<Map<String, String>> alerts = [
      {
        'date': '01 - 11 - 2025 (10:01:52)',
        'type': 'Intruso detectado',
        'time': '12 minutos detectado',
        'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d'
      },
      {
        'date': '01 - 11 - 2024 (10:01:52)',
        'type': 'Intruso detectado',
        'time': '12 minutos detectado',
        'image': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e'
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              'Cámara de monitoreo',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryTextColor),
            ),
            Text(
              'Esto es lo que está sucediendo ahora',
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // 1. Feed de la Cámara (Imagen grande)
          Container(
            width: double.infinity,
            height: 250,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                    'https://images.unsplash.com/photo-1576013551627-0cc20b96c2a7'), // Imagen de la piscina
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                // Timestamp sobre la imagen
                const Positioned(
                  top: 10,
                  left: 10,
                  child: Text(
                    '01 - 11 - 2025  10:22:12',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        shadows: [Shadow(blurRadius: 5)]),
                  ),
                ),
                // Icono de señal/vivo
                Positioned(
                  top: 10,
                  right: 10,
                  child: Icon(Icons.sensors,
                      color: Colors.white.withOpacity(0.8), size: 20),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 2. Cabecera de Alertas con Badge
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Row(
              children: [
                Text(
                  'Alertas',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: alerts.isEmpty ? Colors.grey[200] : Colors.red[50],
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    '${alerts.length}',
                    style: TextStyle(
                      color: alerts.isEmpty ? Colors.grey : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // 3. Contenido: Lista o Estado Vacío
          Expanded(
            child: alerts.isEmpty
                ? _buildEmptyState(context)
                : _buildAlertsList(alerts, context),
          ),
        ],
      ),
    );
  }

  // Widget para cuando NO hay alertas
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'No hay alertas',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142)),
          ),
          const SizedBox(height: 8),
          Text(
            'Aquí verás las alertas de personas\nno autorizadas',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
          const SizedBox(height: 60), // Ajuste para centrar visualmente
        ],
      ),
    );
  }

  // Widget para la lista de alertas
  Widget _buildAlertsList(
      List<Map<String, String>> alerts, BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        final bool isFirst =
            index == 0; // La primera alerta suele tener el borde resaltado

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isFirst
                  ? Colors.red.withOpacity(0.5)
                  : const Color(0xFFF0F0F0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(alert['image']!,
                    width: 60, height: 60, fit: BoxFit.cover),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert['date']!,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryTextColor),
                    ),
                    Text(
                      alert['type']!,
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      alert['time']!,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
