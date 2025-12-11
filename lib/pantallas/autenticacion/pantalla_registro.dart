// Pantalla de Registro
// Registro de nuevos usuarios

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../componentes/campo_texto_personalizado.dart';
import '../../componentes/boton_primario.dart';

class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _ocultarPassword = true;
  bool _ocultarConfirmPassword = true;
  bool _aceptaTerminos = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_aceptaTerminos) {
      _mostrarError('Debes aceptar los términos y condiciones');
      return;
    }

    final authService = context.read<ServicioAutenticacion>();
    final exito = await authService.registrarUsuario(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      nombre: _nombreController.text.trim(),
      apellido: _apellidoController.text.trim(),
      telefono: _telefonoController.text.trim(),
    );

    if (exito && mounted) {
      context.go('/');
    } else if (mounted && authService.mensajeError != null) {
      _mostrarError(authService.mensajeError!);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: TemaApp.colorError,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<ServicioAutenticacion>();
    final cargando = authService.estado == EstadoAuth.cargando;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Crear cuenta'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInDown(
                  child: Text(
                    'Completa tu información',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                FadeInDown(
                  delay: const Duration(milliseconds: 100),
                  child: Text(
                    'Crea tu cuenta para empezar a gestionar tu negocio',
                    style: TextStyle(color: TemaApp.colorTextoSecundario),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Nombre y Apellido
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Row(
                    children: [
                      Expanded(
                        child: CampoTextoPersonalizado(
                          controller: _nombreController,
                          label: 'Nombre',
                          prefixIcon: Icons.person_outline,
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CampoTextoPersonalizado(
                          controller: _apellidoController,
                          label: 'Apellido',
                          prefixIcon: Icons.person_outline,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 300),
                  child: CampoTextoPersonalizado(
                    controller: _emailController,
                    label: 'Correo electrónico',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (!v.contains('@')) return 'Correo inválido';
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 20),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: CampoTextoPersonalizado(
                    controller: _telefonoController,
                    label: 'Teléfono',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                ),
                
                const SizedBox(height: 20),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: CampoTextoPersonalizado(
                    controller: _passwordController,
                    label: 'Contraseña',
                    prefixIcon: Icons.lock_outline,
                    obscureText: _ocultarPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ocultarPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      ),
                      onPressed: () => setState(() => _ocultarPassword = !_ocultarPassword),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (v.length < 6) return 'Mínimo 6 caracteres';
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 20),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  child: CampoTextoPersonalizado(
                    controller: _confirmPasswordController,
                    label: 'Confirmar contraseña',
                    prefixIcon: Icons.lock_outline,
                    obscureText: _ocultarConfirmPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ocultarConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      ),
                      onPressed: () => setState(() => _ocultarConfirmPassword = !_ocultarConfirmPassword),
                    ),
                    validator: (v) {
                      if (v != _passwordController.text) return 'Las contraseñas no coinciden';
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Términos y condiciones
                FadeInUp(
                  delay: const Duration(milliseconds: 700),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _aceptaTerminos,
                          onChanged: (v) => setState(() => _aceptaTerminos = v!),
                          activeColor: TemaApp.colorPrimario,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'Acepto los ',
                            children: [
                              TextSpan(
                                text: 'términos y condiciones',
                                style: TextStyle(
                                  color: TemaApp.colorPrimario,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 800),
                  child: BotonPrimario(
                    texto: 'Crear cuenta',
                    onPressed: cargando ? null : _registrar,
                    cargando: cargando,
                    ancho: double.infinity,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 900),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('¿Ya tienes cuenta? '),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: const Text('Inicia sesión'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
