// Pantalla de Recuperar Contraseña
// Envío de email para restablecer contraseña

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../componentes/campo_texto_personalizado.dart';
import '../../componentes/boton_primario.dart';

class PantallaRecuperarPassword extends StatefulWidget {
  const PantallaRecuperarPassword({super.key});

  @override
  State<PantallaRecuperarPassword> createState() => _PantallaRecuperarPasswordState();
}

class _PantallaRecuperarPasswordState extends State<PantallaRecuperarPassword> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailEnviado = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _enviarEmail() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = context.read<ServicioAutenticacion>();
    final exito = await authService.recuperarPassword(_emailController.text.trim());

    if (exito && mounted) {
      setState(() => _emailEnviado = true);
    } else if (mounted && authService.mensajeError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authService.mensajeError!),
          backgroundColor: TemaApp.colorError,
        ),
      );
    }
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
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _emailEnviado ? _buildExito() : _buildFormulario(cargando),
        ),
      ),
    );
  }

  Widget _buildFormulario(bool cargando) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                size: 40,
                color: TemaApp.colorPrimario,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: Text(
              'Recuperar contraseña',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          FadeInDown(
            delay: const Duration(milliseconds: 200),
            child: Text(
              'Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.',
              style: TextStyle(color: TemaApp.colorTextoSecundario),
            ),
          ),
          
          const SizedBox(height: 32),
          
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: CampoTextoPersonalizado(
              controller: _emailController,
              label: 'Correo electrónico',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Ingresa tu correo';
                if (!v.contains('@')) return 'Correo inválido';
                return null;
              },
            ),
          ),
          
          const SizedBox(height: 32),
          
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: BotonPrimario(
              texto: 'Enviar enlace',
              onPressed: cargando ? null : _enviarEmail,
              cargando: cargando,
              ancho: double.infinity,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExito() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FadeInDown(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: TemaApp.colorExito.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_email_read_rounded,
              size: 60,
              color: TemaApp.colorExito,
            ),
          ),
        ),
        
        const SizedBox(height: 32),
        
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: Text(
            '¡Email enviado!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Revisa tu bandeja de entrada y sigue las instrucciones para restablecer tu contraseña.',
              textAlign: TextAlign.center,
              style: TextStyle(color: TemaApp.colorTextoSecundario),
            ),
          ),
        ),
        
        const SizedBox(height: 40),
        
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: BotonPrimario(
            texto: 'Volver al login',
            onPressed: () => context.go('/auth/login'),
          ),
        ),
      ],
    );
  }
}
