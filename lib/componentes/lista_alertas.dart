// Componente Lista Alertas
// Widget para mostrar alertas en el dashboard

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';
import '../modelos/alerta.dart';

class ListaAlertas extends StatelessWidget {
  final List<Alerta> alertas;
  final VoidCallback? onVerTodas;

  const ListaAlertas({
    super.key,
    required this.alertas,
    this.onVerTodas,
  });

  @override
  Widget build(BuildContext context) {
    if (alertas.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Alertas recientes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (onVerTodas != null)
              TextButton(
                onPressed: onVerTodas,
                child: const Text('Ver todas'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...alertas.take(3).map((alerta) => _buildAlerta(context, alerta)),
      ],
    );
  }

  Widget _buildAlerta(BuildContext context, Alerta alerta) {
    final color = Color(alerta.colorHex);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_obtenerIcono(alerta.tipo), color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alerta.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (alerta.mensaje != null)
                  Text(
                    alerta.mensaje!,
                    style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (!alerta.leida)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }

  IconData _obtenerIcono(String tipo) {
    switch (tipo) {
      case 'stock_bajo':
        return Icons.inventory_rounded;
      case 'venta_realizada':
        return Icons.shopping_cart_rounded;
      case 'nuevo_usuario':
        return Icons.person_add_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }
}
