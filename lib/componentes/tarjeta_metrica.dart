// Componente Tarjeta Métrica
// Tarjeta para mostrar métricas en el dashboard

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';

class TarjetaMetrica extends StatelessWidget {
  final String titulo;
  final double valor;
  final IconData icono;
  final Color color;
  final bool esMoneda;
  final String? subtitulo;
  final double? cambio;

  const TarjetaMetrica({
    super.key,
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
    this.esMoneda = false,
    this.subtitulo,
    this.cambio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(TemaApp.radioTarjeta),
        boxShadow: TemaApp.sombraSuave,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: color, size: 22),
              ),
              if (cambio != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: cambio! >= 0
                        ? TemaApp.colorExito.withOpacity(0.1)
                        : TemaApp.colorError.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        cambio! >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 12,
                        color: cambio! >= 0 ? TemaApp.colorExito : TemaApp.colorError,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${cambio!.abs().toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: cambio! >= 0 ? TemaApp.colorExito : TemaApp.colorError,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            titulo,
            style: TextStyle(
              color: TemaApp.colorTextoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            esMoneda ? '€${valor.toStringAsFixed(2)}' : valor.toStringAsFixed(0),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitulo != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitulo!,
              style: TextStyle(
                color: TemaApp.colorTextoSecundario,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
