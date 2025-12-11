// Componente Tarjeta Venta
// Tarjeta para mostrar una venta en lista

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../configuracion/tema.dart';
import '../modelos/venta.dart';

class TarjetaVenta extends StatelessWidget {
  final Venta venta;
  final VoidCallback? onTap;

  const TarjetaVenta({
    super.key,
    required this.venta,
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
                color: TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.receipt_rounded,
                color: TemaApp.colorPrimario,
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
                      Text(
                        venta.numeroVenta ?? 'Venta',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _colorEstado.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          venta.estadoFormateado,
                          style: TextStyle(
                            color: _colorEstado,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 14, color: TemaApp.colorTextoSecundario),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('dd/MM/yy HH:mm').format(venta.fecha),
                        style: TextStyle(
                          color: TemaApp.colorTextoSecundario,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.shopping_bag_outlined, size: 14, color: TemaApp.colorTextoSecundario),
                      const SizedBox(width: 4),
                      Text(
                        '${venta.cantidadTotal} items',
                        style: TextStyle(
                          color: TemaApp.colorTextoSecundario,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(venta.metodoPago?.iconoFlutter ?? Icons.payment, size: 16, color: TemaApp.colorTextoSecundario),
                          const SizedBox(width: 4),
                          Text(
                            venta.nombreMetodoPago,
                            style: TextStyle(
                              color: TemaApp.colorTextoSecundario,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        venta.totalFormateado(),
                        style: const TextStyle(
                          color: TemaApp.colorExito,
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

  Color get _colorEstado {
    switch (venta.estado) {
      case 'completada':
        return TemaApp.colorExito;
      case 'pendiente':
        return TemaApp.colorAdvertencia;
      case 'cancelada':
        return TemaApp.colorError;
      default:
        return TemaApp.colorTextoSecundario;
    }
  }
}
