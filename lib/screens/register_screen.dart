import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:redsocial/services/auth_service.dart';
import 'package:redsocial/services/auth_validator.dart';

const _naranjaApex = Color(0xFFF97316);
const _negroApex = Color(0xFF0B0B0F);
const _blancoApex = Color(0xFFF5F5F7);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.authService = const AuthService()});

  final AuthService authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmarController = TextEditingController();

  bool _mostrarContrasena = false;
  bool _mostrarConfirmacion = false;
  bool _creandoCuenta = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  // validaciones para crear la cuenta
  String? _validarNombre(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa tu nombre';
    }
    if (value.trim().length < 2) {
      return 'El nombre es muy corto';
    }
    return null;
  }

  String? _validarConfirmacion(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (value != _passwordController.text) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  Future<void> _registrarse() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _creandoCuenta = true);
    try {
      await widget.authService.createAccount(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Cuenta creada. Ahora inicia sesión.')),
        );
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AuthService.messageForError(error))),
        );
    } finally {
      if (mounted) setState(() => _creandoCuenta = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _blancoApex,
      appBar: AppBar(
        title: const Text('Crear cuenta'),
        backgroundColor: _blancoApex,
        foregroundColor: const Color.fromARGB(200, 0, 0, 0),
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Únete a ApexVerse',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: _negroApex,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Crea tu cuenta para empezar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                          const SizedBox(height: 28),

                          TextFormField(
                            key: const Key('register_nombre'),
                            controller: _nombreController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: _decoracionCampo(
                              'Nombre',
                              Icons.person_outline,
                            ),
                            validator: _validarNombre,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            key: const Key('register_email'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: _decoracionCampo(
                              'Correo electrónico',
                              Icons.mail_outline,
                            ),
                            validator: AuthValidator.validarEmail,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            key: const Key('register_password'),
                            controller: _passwordController,
                            obscureText: !_mostrarContrasena,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            decoration: _decoracionCampo(
                              'Contraseña',
                              Icons.lock_outline,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _mostrarContrasena
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(
                                  () =>
                                      _mostrarContrasena = !_mostrarContrasena,
                                ),
                              ),
                            ),
                            validator: AuthValidator.validarPassword,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            key: const Key('register_confirmar'),
                            controller: _confirmarController,
                            obscureText: !_mostrarConfirmacion,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _registrarse(),
                            decoration: _decoracionCampo(
                              'Confirmar contraseña',
                              Icons.lock_outline,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _mostrarConfirmacion
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _mostrarConfirmacion =
                                      !_mostrarConfirmacion,
                                ),
                              ),
                            ),
                            validator: _validarConfirmacion,
                          ),
                          const SizedBox(height: 28),

                          FilledButton(
                            key: const Key('register_button'),
                            onPressed: _creandoCuenta ? null : _registrarse,
                            style: FilledButton.styleFrom(
                              backgroundColor: _naranjaApex,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _creandoCuenta
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Crear cuenta',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('¿Ya tienes cuenta?'),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text(
                                  'Inicia sesión',
                                  style: TextStyle(
                                    color: _naranjaApex,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

InputDecoration _decoracionCampo(
  String label,
  IconData icono, {
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icono),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _naranjaApex, width: 2),
    ),
  );
}
