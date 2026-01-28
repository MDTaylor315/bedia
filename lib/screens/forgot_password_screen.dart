// lib/screens/forgot_password_screen.dart
import 'package:flutter/material.dart';
import 'package:intruder_alert/theme/app_theme.dart';
import 'package:intruder_alert/widgets/textform_field.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/request_handler.dart';
import '../utils/dialog_helper.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();

  @override
  void dispose() {
    _usuarioController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    final response = await RequestHandler.handle(
      context,
      () => authProvider.forgotPassword(
        usuario: _usuarioController.text.trim(),
      ),
    );

    if (response != null && response.isSuccess) {
      if (!mounted) return;

      DialogHelper.showSuccessDialog(
        context,
        'Se ha enviado un correo con las instrucciones para recuperar tu contraseña.',
        title: 'Correo enviado',
        onClose: () {
          Navigator.pushReplacementNamed(context, '/login');
        },
      );
    }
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
                  'assets/img/password.png',
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.4,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 40),
                Text(
                  '¿Olvidaste tu contraseña?',
                  style: Theme.of(context).textTheme.displayLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Ingresa tu correo para recuperar tu acceso',
                  style: Theme.of(context).textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Usuario
                TextFormFieldWidget(
                  controller: _usuarioController,
                  labelText: 'Correo electrónico',
                  hintText: 'ejemplo@gmail.com',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa tu correo electrónico';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _handleContinue,
                    child: Text(
                      'Continuar',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '¿Recordaste tu contraseña? ',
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
