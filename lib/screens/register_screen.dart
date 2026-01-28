// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:intruder_alert/widgets/textform_field.dart';
import 'package:provider/provider.dart';
import '../providers/registration_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _edadController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;
  String _sexo = 'M';

  @override
  void dispose() {
    _usuarioController.dispose();
    _nombresController.dispose();
    _apellidosController.dispose();
    _edadController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Debes aceptar los términos y condiciones',
            style: Theme.of(context)
                .textTheme
                .displaySmall!
                .copyWith(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Guardar datos en RegistrationProvider
    final registrationProvider = context.read<RegistrationProvider>();
    registrationProvider.setRegistrationData(
      usuario: _usuarioController.text.trim(),
      contrasena: _passwordController.text,
      nombres: _nombresController.text.trim(),
      apellidos: _apellidosController.text.trim(),
      edad: int.parse(_edadController.text),
      sexo: _sexo,
    );

    // Navegar a NewMemberScreen para capturar foto
    if (!mounted) return;
    Navigator.pushNamed(context, '/new-member');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.primaryTextColor),
          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo
                Image.asset(
                  'assets/img/logo.png',
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 24),
                Text(
                  'Registrarme',
                  style: Theme.of(context).textTheme.displayLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Ingresa tus datos para continuar',
                  style: Theme.of(context).textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // Usuario
                TextFormFieldWidget(
                  controller: _usuarioController,
                  labelText: 'Nombre de usuario',
                  hintText: 'Ejemplo Test',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa tu usuario';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Nombres
                TextFormFieldWidget(
                  controller: _nombresController,
                  labelText: 'Nombres',
                  hintText: 'Juan Carlos',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa tus nombres';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),
                // Apellidos
                TextFormFieldWidget(
                  controller: _apellidosController,
                  labelText: 'Apellidos',
                  hintText: 'Pérez García',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa tus apellidos';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Edad y Sexo en fila
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormFieldWidget(
                            controller: _edadController,
                            labelText: 'Edad',
                            hintText: '25',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ingresa tu edad';
                              }
                              final edad = int.tryParse(value);
                              if (edad == null || edad < 1 || edad > 120) {
                                return 'Edad inválida';
                              }
                              return null;
                            },
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sexo',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _sexo,
                            decoration: InputDecoration(
                                filled: true, fillColor: Colors.white),
                            items: const [
                              DropdownMenuItem(
                                  value: 'M',
                                  child: Text(
                                    'Masculino',
                                    style: TextStyle(
                                        color: AppTheme.primaryTextColor,
                                        fontSize: 13),
                                  )),
                              DropdownMenuItem(
                                  value: 'F',
                                  child: Text('Femenino',
                                      style: TextStyle(
                                          color: AppTheme.primaryTextColor,
                                          fontSize: 13))),
                            ],
                            onChanged: (value) {
                              setState(() => _sexo = value!);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Password
                TextFormFieldWidget(
                  controller: _passwordController,
                  labelText: 'Contraseña',
                  hintText: '••••••••••••',
                  obscureText: true,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa tu contraseña';
                    }
                    if (value.length < 6) {
                      return 'La contraseña debe tener al menos 6 caracteres';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),
                // Confirm Password
                TextFormFieldWidget(
                  controller: _confirmPasswordController,
                  labelText: 'Repetir la contraseña',
                  hintText: '••••••••••••',
                  obscureText: true,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() =>
                          _obscureConfirmPassword = !_obscureConfirmPassword);
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirma tu contraseña';
                    }
                    if (value != _passwordController.text) {
                      return 'Las contraseñas no coinciden';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),
                // Terms checkbox
                Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: Checkbox(
                        value: _acceptTerms,
                        onChanged: (value) {
                          setState(() => _acceptTerms = value ?? false);
                        },
                        activeColor: const Color(0xFF7E57C2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        side: const BorderSide(
                          color: Color(
                              0xFF7E57C2), // Color del borde (cuando no está marcado)
                          width:
                              1.0, // Reduce este número para hacerlo más fino (ej. 0.8 o 1.0)
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Acepto los términos y condiciones',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _handleRegister,
                    child: Text(
                      'Registrarme',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '¿Ya tienes cuenta? ',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: AppTheme.primaryTextColor, fontSize: 14),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: Text(
                        'Inicia sesión',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                                color: AppTheme.primaryTextColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
