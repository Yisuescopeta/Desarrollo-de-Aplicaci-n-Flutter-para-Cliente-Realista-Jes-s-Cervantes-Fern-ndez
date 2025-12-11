// Componente Tarjeta Gasto
// Tarjeta para mostrar un gasto en lista

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../configuracion/tema.dart';
import '../modelos/gasto.dart';

class TarjetaGasto extends StatelessWidget {
  final Gasto gasto;
  final VoidCallback? onTap;

  const TarjetaGasto({
    super.key,
    required this.gasto,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: TemaApp.sombraSuave,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: TemaApp.colorError.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: TemaApp.colorError,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          gasto.descripcion,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (gasto.tieneFoto)
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(Icons.photo, size: 18, color: TemaApp.colorTextoSecundario),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: TemaApp.colorTextoSecundario),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('dd/MM/yy').format(gasto.fecha),
                        style: TextStyle(
                          color: TemaApp.colorTextoSecundario,
                          fontSize: 12,
                        ),
                      ),
                      if (gasto.categoria != null) ...[
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: TemaApp.colorPrimario.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            gasto.categoria!,
                            style: const TextStyle(
                              color: TemaApp.colorPrimario,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(gasto.metodoPago?.iconoFlutter ?? Icons.payment, size: 16, color: TemaApp.colorTextoSecundario),
                          const SizedBox(width: 4),
                          Text(
                            gasto.nombreMetodoPago,
                            style: TextStyle(
                              color: TemaApp.colorTextoSecundario,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        gasto.importeTotalFormateado(),
                        style: const TextStyle(
                          color: TemaApp.colorError,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
