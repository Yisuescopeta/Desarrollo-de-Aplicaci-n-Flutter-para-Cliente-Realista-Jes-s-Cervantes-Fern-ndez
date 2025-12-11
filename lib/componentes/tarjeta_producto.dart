// Componente Tarjeta Producto
// Tarjeta para mostrar un producto en catálogo

import 'package:flutter/material.dart';
import '../configuracion/tema.dart';
import '../modelos/producto.dart';

class TarjetaProducto extends StatelessWidget {
  final Producto producto;
  final VoidCallback? onTap;
  final bool esLista;

  const TarjetaProducto({
    super.key,
    required this.producto,
    this.onTap,
    this.esLista = false,
  });

  @override
  Widget build(BuildContext context) {
    if (esLista) {
      return _buildListaTile(context);
    }
    return _buildGridTile(context);
  }

  Widget _buildGridTile(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: TemaApp.sombraSuave,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: producto.categoria?.colorFlutter.withOpacity(0.1) ?? TemaApp.colorPrimario.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: producto.imagenUrl != null
                          ? ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: Image.network(producto.imagenUrl!, fit: BoxFit.cover),
                            )
                          : Icon(
                              Icons.inventory_2_rounded,
                              size: 40,
                              color: producto.categoria?.colorFlutter ?? TemaApp.colorPrimario,
                            ),
                    ),
                    // Badge de stock bajo
                    if (producto.stockBajo)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: TemaApp.colorAdvertencia,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Stock bajo',
                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto.nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          producto.nombreCategoria,
                          style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          producto.precioFormateado(),
                          style: const TextStyle(
                            color: TemaApp.colorPrimario,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: producto.stockBajo ? TemaApp.colorAdvertencia.withOpacity(0.1) : TemaApp.colorExito.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${producto.stock}',
                            style: TextStyle(
                              color: producto.stockBajo ? TemaApp.colorAdvertencia : TemaApp.colorExito,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListaTile(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: TemaApp.sombraSuave,
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: producto.categoria?.colorFlutter.withOpacity(0.1) ?? TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: producto.imagenUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(producto.imagenUrl!, fit: BoxFit.cover),
                    )
                  : Icon(Icons.inventory_2_rounded, color: producto.categoria?.colorFlutter ?? TemaApp.colorPrimario),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(producto.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(producto.nombreCategoria, style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(producto.precioFormateado(), style: const TextStyle(color: TemaApp.colorPrimario, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: producto.stockBajo ? TemaApp.colorAdvertencia.withOpacity(0.1) : TemaApp.colorExito.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${producto.stock} uds',
                    style: TextStyle(color: producto.stockBajo ? TemaApp.colorAdvertencia : TemaApp.colorExito, fontSize: 10, fontWeight: FontWeight.bold),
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
