// Componente Selector Producto
// Modal para seleccionar productos en ventas

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../configuracion/tema.dart';
import '../servicios/servicio_productos.dart';
import '../modelos/producto.dart';

class SelectorProducto extends StatefulWidget {
  final ScrollController scrollController;
  final void Function(Producto producto) onSeleccionar;

  const SelectorProducto({
    super.key,
    required this.scrollController,
    required this.onSeleccionar,
  });

  @override
  State<SelectorProducto> createState() => _SelectorProductoState();
}

class _SelectorProductoState extends State<SelectorProducto> {
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final productosService = context.watch<ServicioProductos>();
    final productos = productosService.buscarPorNombre(_busqueda)
        .where((p) => p.activo && p.stock > 0)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: TemaApp.colorBorde,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Cabecera
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Seleccionar producto',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Búsqueda
                TextField(
                  onChanged: (v) => setState(() => _busqueda = v),
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Buscar producto...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      onPressed: () {}, // TODO: Escanear
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Lista de productos
          Expanded(
            child: productos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 60, color: TemaApp.colorTextoSecundario),
                        const SizedBox(height: 12),
                        Text('No se encontraron productos', style: TextStyle(color: TemaApp.colorTextoSecundario)),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: widget.scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: productos.length,
                    itemBuilder: (context, index) {
                      final producto = productos[index];
                      return _buildItemProducto(producto);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemProducto(Producto producto) {
    return GestureDetector(
      onTap: () => widget.onSeleccionar(producto),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: TemaApp.sombraSuave,
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: producto.categoria?.colorFlutter.withOpacity(0.1) ?? TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: producto.imagenUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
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
                  Row(
                    children: [
                      Text(
                        producto.nombreCategoria,
                        style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: producto.stockBajo ? TemaApp.colorAdvertencia.withOpacity(0.1) : TemaApp.colorExito.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${producto.stock} uds',
                          style: TextStyle(
                            color: producto.stockBajo ? TemaApp.colorAdvertencia : TemaApp.colorExito,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              producto.precioFormateado(),
              style: const TextStyle(color: TemaApp.colorPrimario, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add_rounded, color: TemaApp.colorPrimario, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
