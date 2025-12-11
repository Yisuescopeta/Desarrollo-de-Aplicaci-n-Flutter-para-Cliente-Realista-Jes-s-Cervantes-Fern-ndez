// Componente Botón Social
// Botón para login con redes sociales

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';

class BotonSocial extends StatelessWidget {
  final String icono;
  final String texto;
  final VoidCallback? onPressed;

  const BotonSocial({
    super.key,
    required this.icono,
    required this.texto,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        side: const BorderSide(color: TemaApp.colorBorde),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TemaApp.radioBoton),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icono de Google simulado
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.g_mobiledata_rounded,
              size: 24,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            texto,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
