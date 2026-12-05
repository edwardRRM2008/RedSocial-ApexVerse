import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:redsocial/services/auth_service.dart';
import 'package:redsocial/services/auth_validator.dart';

const _naranjaApex = Color(0xFFF97316);
const _negroApex = Color(0xFF0B0B0F);
const _blancoApex = Color(0xFFF5F5F7);

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.authService = const AuthService(),
    this.initialEmail = '',
  });

  final AuthService authService;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _enviarEnlace() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _enviando = true);
    try {
      await widget.authService.sendPasswordResetEmail(
        _emailController.text.trim(),
      );
      if (!mounted) return;
      _mostrarMensaje(
        'Firebase aceptó la solicitud. Si el correo pertenece a una cuenta, '
        'revisa tu bandeja de entrada y la carpeta de spam.',
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      if (error.code == 'user-not-found') {
        _mostrarMensaje(
          'Firebase aceptó la solicitud. Si el correo pertenece a una cuenta, '
          'revisa tu bandeja de entrada y la carpeta de spam.',
        );
      } else {
        _mostrarMensaje(AuthService.messageForError(error), esError: true);
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _mostrarMensaje(String mensaje, {bool esError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: esError ? _negroApex : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _blancoApex,
      appBar: AppBar(
        title: const Text('Recuperar contraseña'),
        backgroundColor: _blancoApex,
        foregroundColor: _negroApex,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.lock_reset_rounded,
                      size: 64,
                      color: _naranjaApex,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '¿Olvidaste tu contraseña?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _negroApex,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Ingresa el correo de tu cuenta y te enviaremos un '
                      'enlace para crear una contraseña nueva.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF707078), fontSize: 15),
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      key: const Key('forgot_password_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      onFieldSubmitted: (_) => _enviarEnlace(),
                      decoration: InputDecoration(
                        labelText: 'Correo electrónico',
                        hintText: 'nombre@ejemplo.com',
                        prefixIcon: const Icon(Icons.mail_outline_rounded),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: _naranjaApex,
                            width: 1.5,
                          ),
                        ),
                      ),
                      validator: AuthValidator.validarEmail,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        key: const Key('send_reset_email_button'),
                        onPressed: _enviando ? null : _enviarEnlace,
                        style: FilledButton.styleFrom(
                          backgroundColor: _naranjaApex,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _enviando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Enviar enlace',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: _naranjaApex,
                      ),
                      child: const Text('Volver al inicio de sesión'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
