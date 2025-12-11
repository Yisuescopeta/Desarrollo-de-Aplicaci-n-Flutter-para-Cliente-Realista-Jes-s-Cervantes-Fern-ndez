// Pantalla de Verificación
// Verificación de email después del registro

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../componentes/boton_primario.dart';

class PantallaVerificacion extends StatelessWidget {
  const PantallaVerificacion({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: TemaApp.colorPrimario.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.email_outlined,
                    size: 60,
                    color: TemaApp.colorPrimario,
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Text(
                  'Verifica tu email',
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
                    'Te hemos enviado un email de verificación. Por favor, revisa tu bandeja de entrada y haz clic en el enlace para activar tu cuenta.',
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
              
              const SizedBox(height: 16),
              
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: TextButton(
                  onPressed: () {
                    // Reenviar email de verificación
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Email reenviado'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text('Reenviar email'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
