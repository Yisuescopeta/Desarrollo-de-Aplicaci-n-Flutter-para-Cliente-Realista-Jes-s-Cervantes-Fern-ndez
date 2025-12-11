// Componente Item Carrito
// Item de producto en el carrito de ventas

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';
import '../servicios/servicio_ventas.dart';

class ItemCarritoWidget extends StatelessWidget {
  final ItemCarrito item;
  final void Function(int cantidad) onCantidadCambiada;
  final VoidCallback onEliminar;

  const ItemCarritoWidget({
    super.key,
    required this.item,
    required this.onCantidadCambiada,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.producto.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: TemaApp.colorError,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => onEliminar(),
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
            // Imagen
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: item.producto.categoria?.colorFlutter.withOpacity(0.1) ?? TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: item.producto.imagenUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(item.producto.imagenUrl!, fit: BoxFit.cover),
                    )
                  : Icon(Icons.inventory_2_rounded, color: item.producto.categoria?.colorFlutter ?? TemaApp.colorPrimario),
            ),
            const SizedBox(width: 16),
            
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.producto.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.producto.precioFormateado(),
                    style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 13),
                  ),
                ],
              ),
            ),
            
            // Controles de cantidad
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '€${item.subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(color: TemaApp.colorPrimario, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Botón restar
                      GestureDetector(
                        onTap: () {
                          if (item.cantidad > 1) {
                            onCantidadCambiada(item.cantidad - 1);
                          } else {
                            onEliminar();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            item.cantidad > 1 ? Icons.remove_rounded : Icons.delete_outline_rounded,
                            size: 18,
                            color: item.cantidad > 1 ? TemaApp.colorTexto : TemaApp.colorError,
                          ),
                        ),
                      ),
                      
                      // Cantidad
                      Container(
                        constraints: const BoxConstraints(minWidth: 36),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '${item.cantidad}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      
                      // Botón sumar
                      GestureDetector(
                        onTap: () {
                          if (item.cantidad < item.producto.stock) {
                            onCantidadCambiada(item.cantidad + 1);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: item.cantidad < item.producto.stock ? TemaApp.colorPrimario : TemaApp.colorTextoSecundario,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
