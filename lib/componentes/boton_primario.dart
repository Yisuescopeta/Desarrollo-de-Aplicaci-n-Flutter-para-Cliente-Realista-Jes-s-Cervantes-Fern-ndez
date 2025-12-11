// Componente Botón Primario
// Botón principal con animaciones y estados

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';

class BotonPrimario extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;
  final double? ancho;
  final IconData? icono;
  final Color? color;
  final bool outlined;

  const BotonPrimario({
    super.key,
    required this.texto,
    this.onPressed,
    this.cargando = false,
    this.ancho,
    this.icono,
    this.color,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorBoton = color ?? TemaApp.colorPrimario;
    
    if (outlined) {
      return SizedBox(
        width: ancho,
        height: 54,
        child: OutlinedButton(
          onPressed: cargando ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: colorBoton, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TemaApp.radioBoton),
            ),
          ),
          child: _buildContenido(colorBoton),
        ),
      );
    }

    return SizedBox(
      width: ancho,
      height: 54,
      child: ElevatedButton(
        onPressed: cargando ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorBoton,
          foregroundColor: Colors.white,
          disabledBackgroundColor: colorBoton.withOpacity(0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TemaApp.radioBoton),
          ),
        ),
        child: _buildContenido(Colors.white),
      ),
    );
  }

  Widget _buildContenido(Color colorTexto) {
    if (cargando) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            outlined ? TemaApp.colorPrimario : Colors.white,
          ),
        ),
      );
    }

    if (icono != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 20),
          const SizedBox(width: 8),
          Text(
            texto,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: outlined ? colorTexto : null,
            ),
          ),
        ],
      );
    }

    return Text(
      texto,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: outlined ? colorTexto : null,
      ),
    );
  }
}
