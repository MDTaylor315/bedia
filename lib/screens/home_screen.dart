import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import '../providers/auth_provider.dart';
import '../models/home_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar los hogares del usuario cuando se abre la pantalla
    // Usar addPostFrameCallback para evitar problemas de build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserHomes();
    });
  }

  Future<void> _loadUserHomes() async {
    try {
      final authProvider = context.read<AuthProvider>();
      final homeProvider = context.read<HomeProvider>();
      final token = authProvider.accessToken;
      final usuario = authProvider.usuario;

      if (token != null && usuario != null) {
        await homeProvider.loadUserHomes(
          idUsuario: usuario.idUsuario,
          token: token,
        );
      }
    } catch (e) {
      debugPrint('Error loading user homes: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, homeProvider, _) {
        final homes = homeProvider.homes;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 2.0,
            shadowColor: Colors.black.withOpacity(0.5),
            leading: const Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: CircleAvatar(
                backgroundImage:
                    NetworkImage('https://via.placeholder.com/150'),
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('¡Qué bueno tenerte en casa!',
                    style: Theme.of(context).textTheme.displaySmall),
                Text('Mark 💜',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryTextColor)),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.black),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.black),
                onPressed: () {},
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 30.0, vertical: 30.0),
            child: homes.isEmpty
                ? _buildEmptyState(context)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hogares registrados',
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  color: AppTheme.primaryTextColor,
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(height: 20),
                      _buildHomeList(context, homes),
                    ],
                  ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.only(left: 30.0, right: 30.0, bottom: 20.0),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/add-home');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Agregar hogar',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- WIDGET PARA ESTADO CON ELEMENTOS ---
  Widget _buildHomeList(BuildContext context, List<Home> homes) {
    return Column(
      children: homes.map((home) => _buildHomeCard(context, home)).toList(),
    );
  }

  Widget _buildHomeCard(BuildContext context, Home home) {
    return GestureDetector(
      onTap: () {
        // Seleccionar el hogar antes de ir a monitoreo
        context.read<HomeProvider>().selectHome(home.idHogar.toString());
        Navigator.pushNamed(context, '/home-monitoring');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF0F0F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icono grande provisional
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  Icons.home,
                  size: 40,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hogar #${home.idHogar}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryTextColor,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Toca para monitorear',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET PARA ESTADO VACÍO (TU CÓDIGO ORIGINAL) ---
  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Opacity(
            opacity: 0.8,
            child: Image.asset('assets/img/home-no-spaces.png'),
          ),
        ),
        const SizedBox(height: 40),
        Text(
          'No hay espacios\nconfigurados',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: 12),
        Text(
          'Agrega tu hogar y empieza a monitorear',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ],
    );
  }
}
