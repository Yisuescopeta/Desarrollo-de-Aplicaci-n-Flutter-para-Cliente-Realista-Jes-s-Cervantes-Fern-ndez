// Pantalla de Login
// Inicio de sesión con email, contraseña y Google

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../proveedores/proveedor_idioma.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../componentes/campo_texto_personalizado.dart';
import '../../componentes/boton_primario.dart';
import '../../componentes/boton_social.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _ocultarPassword = true;
  bool _recordarme = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = context.read<ServicioAutenticacion>();
    final exito = await authService.iniciarSesionEmail(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (exito && mounted) {
      context.go('/');
    } else if (mounted && authService.mensajeError != null) {
      _mostrarError(authService.mensajeError!);
    }
  }

  Future<void> _iniciarSesionGoogle() async {
    final authService = context.read<ServicioAutenticacion>();
    await authService.iniciarSesionGoogle();
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: TemaApp.colorError,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final authService = context.watch<ServicioAutenticacion>();
    final idioma = context.watch<ProveedorIdioma>();
    final cargando = authService.estado == EstadoAuth.cargando;

    return Scaffold(
      body: Container(
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              TemaApp.colorPrimario.withOpacity(0.1),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Botón de cambio de idioma arriba a la derecha
              Positioned(
                top: 16,
                right: 16,
                child: FadeInRight(
                  child: Material(
                    color: TemaApp.colorPrimario.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => idioma.alternarIdioma(),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.language_rounded, size: 20, color: TemaApp.colorPrimario),
                            const SizedBox(width: 6),
                            Text(
                              idioma.esEspanol ? 'ES' : 'EN',
                              style: const TextStyle(
                                color: TemaApp.colorPrimario,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Contenido principal
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                
                    // Logo y título
                FadeInDown(
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: TemaApp.gradientePrimario,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: TemaApp.sombraFuerte,
                        ),
                        child: const Icon(
                          Icons.rocket_launch_rounded,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        idioma.t('welcome_back'),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        idioma.traducir('Inicia sesión para continuar', 'Sign in to continue'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: TemaApp.colorTextoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Formulario
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CampoTextoPersonalizado(
                          controller: _emailController,
                          label: idioma.t('email'),
                          hint: 'tu@email.com',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return idioma.traducir('Ingresa tu correo', 'Enter your email');
                            }
                            if (!value.contains('@')) {
                              return idioma.t('invalid_email');
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 20),
                        
                        CampoTextoPersonalizado(
                          controller: _passwordController,
                          label: idioma.t('password'),
                          hint: '••••••••',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _ocultarPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _ocultarPassword 
                                  ? Icons.visibility_outlined 
                                  : Icons.visibility_off_outlined,
                              color: TemaApp.colorTextoSecundario,
                            ),
                            onPressed: () {
                              setState(() => _ocultarPassword = !_ocultarPassword);
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return idioma.traducir('Ingresa tu contraseña', 'Enter your password');
                            }
                            if (value.length < 6) {
                              return idioma.t('min_characters');
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Recordarme y olvidé contraseña
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _recordarme,
                                    onChanged: (v) => setState(() => _recordarme = v!),
                                    activeColor: TemaApp.colorPrimario,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  idioma.traducir('Recordarme', 'Remember me'),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => context.push('/auth/recuperar'),
                              child: Text(idioma.t('forgot_password')),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Botón iniciar sesión
                        BotonPrimario(
                          texto: idioma.t('login'),
                          onPressed: cargando ? null : _iniciarSesion,
                          cargando: cargando,
                          ancho: double.infinity,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Separador
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: Row(
                    children: [
                      Expanded(child: Divider(color: TemaApp.colorBorde)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          idioma.traducir('O continúa con', 'Or continue with'),
                          style: TextStyle(color: TemaApp.colorTextoSecundario),
                        ),
                      ),
                      Expanded(child: Divider(color: TemaApp.colorBorde)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Botones sociales
                FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      BotonSocial(
                        icono: 'assets/icons/google.svg',
                        texto: 'Google',
                        onPressed: _iniciarSesionGoogle,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Link registro
                FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        idioma.t('no_account'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.push('/auth/registro'),
                        child: Text(
                          idioma.t('register'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
