// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intruder_alert/providers/camera_provider.dart';
import 'package:intruder_alert/providers/camera_stream_provider.dart';
import 'package:intruder_alert/providers/member_provider.dart';
import 'package:intruder_alert/providers/new_member_screen_provider.dart';
import 'package:intruder_alert/providers/home_provider.dart';
import 'package:intruder_alert/providers/registration_provider.dart';
import 'package:intruder_alert/screens/add_home_screen.dart';
import 'package:intruder_alert/screens/add_member_screen.dart';
import 'package:intruder_alert/screens/add_space_screen.dart';
import 'package:intruder_alert/screens/camera_monitoring_screen.dart';
import 'package:intruder_alert/screens/home_monitoring_screen.dart';
import 'package:intruder_alert/screens/new_member_screen.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  // Asegurar que los bindings de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar las variables de entorno desde .env
  await dotenv.load(fileName: ".env");

  // Capturar errores de Flutter antes de que crashee
  FlutterError.onError = (FlutterErrorDetails details) {
    debugPrint('FlutterError caught: ${details.exception}');
    debugPrintStack(stackTrace: details.stack);
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..initialize(),
        ),
        ChangeNotifierProvider(
          create: (_) => CameraProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => CameraStreamProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => MemberProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => NewMemberScreenProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => HomeProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RegistrationProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Home Security',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);

          // Obtenemos el factor de escala actual del sistema
          final double currentScale = mediaQuery.textScaler.scale(1.0);

          // Limitamos ese valor entre 0.9 y 1.1
          final double clampedScale = currentScale.clamp(1.1, 1.1);

          return MediaQuery(
            // Creamos un nuevo TextScaler con el valor limitado
            data: mediaQuery.copyWith(
              textScaler: TextScaler.linear(clampedScale),
            ),
            child: child!,
          );
        },
        initialRoute: '/',
        //home: const HomeScreen(),
        routes: {
          '/': (context) => const SplashScreen(),
          '/welcome': (context) => const WelcomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/reset-password': (context) => const ResetPasswordScreen(),
          '/home': (context) => const HomeScreen(),
          '/new-member': (context) => const NewMemberScreen(isFirstLogin: true),
          '/add-home': (context) => const AddHomeScreen(), // Añade esta línea
          '/home-monitoring': (context) => const HomeMonitoringScreen(),
          '/add-space': (context) => const AddSpaceScreen(),
          '/add-member': (context) => const AddMemberScreen(),
          '/camera-monitoring': (context) => const CameraMonitoringScreen(),
        },
      ),
    );
  }
}
