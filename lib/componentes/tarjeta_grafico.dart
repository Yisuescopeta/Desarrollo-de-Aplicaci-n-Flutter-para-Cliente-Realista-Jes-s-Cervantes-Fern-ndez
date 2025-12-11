// Componente Tarjeta Gráfico
// Contenedor para gráficos con título

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';

class TarjetaGrafico extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final Widget child;
  final List<Widget>? acciones;

  const TarjetaGrafico({
    super.key,
    required this.titulo,
    this.subtitulo,
    required this.child,
    this.acciones,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitulo != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitulo!,
                      style: TextStyle(
                        color: TemaApp.colorTextoSecundario,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
              if (acciones != null) Row(children: acciones!),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
