// Pantalla Detalle Producto
// Muestra los detalles de un producto

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_productos.dart';
import '../../modelos/producto.dart';
import '../../componentes/shimmer_lista.dart';

class PantallaDetalleProducto extends StatefulWidget {
  final String idProducto;

  const PantallaDetalleProducto({super.key, required this.idProducto});

  @override
  State<PantallaDetalleProducto> createState() => _PantallaDetalleProductoState();
}

class _PantallaDetalleProductoState extends State<PantallaDetalleProducto> {
  Producto? _producto;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarProducto();
  }

  Future<void> _cargarProducto() async {
    final producto = await context.read<ServicioProductos>().obtenerProducto(widget.idProducto);
    setState(() {
      _producto = producto;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Producto')),
        body: const ShimmerLista(),
      );
    }

    if (_producto == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Producto')),
        body: const Center(child: Text('Producto no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_producto!.nombre),
        actions: [
          IconButton(icon: const Icon(Icons.edit_rounded), onPressed: () {}),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'duplicar', child: Text('Duplicar')),
              PopupMenuItem(
                value: 'eliminar',
                child: Text('Eliminar', style: TextStyle(color: TemaApp.colorError)),
              ),
            ],
            onSelected: (v) {
              if (v == 'eliminar') _eliminarProducto();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen y precio
            FadeInDown(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: TemaApp.sombraSuave,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: TemaApp.colorPrimario.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _producto!.imagenUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(_producto!.imagenUrl!, fit: BoxFit.cover),
                            )
                          : const Icon(Icons.inventory_2_rounded, size: 50, color: TemaApp.colorPrimario),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _producto!.precioFormateado(),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: TemaApp.colorPrimario,
                      ),
                    ),
                    if (_producto!.costo > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Costo: €${_producto!.costo.toStringAsFixed(2)} • Margen: ${_producto!.porcentajeMargen.toStringAsFixed(1)}%',
                        style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _producto!.stockBajo
                            ? TemaApp.colorAdvertencia.withOpacity(0.1)
                            : TemaApp.colorExito.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_producto!.stock} en stock',
                        style: TextStyle(
                          color: _producto!.stockBajo ? TemaApp.colorAdvertencia : TemaApp.colorExito,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Acciones rápidas
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: Row(
                children: [
                  Expanded(
                    child: _buildAccionRapida(
                      Icons.add_rounded,
                      'Agregar stock',
                      TemaApp.colorExito,
                      () => _mostrarDialogoStock(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildAccionRapida(
                      Icons.remove_rounded,
                      'Reducir stock',
                      TemaApp.colorError,
                      () => _mostrarDialogoStock(false),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Información
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: _buildSeccion('Información', [
                _buildFila('Categoría', _producto!.nombreCategoria),
                if (_producto!.codigoBarras != null)
                  _buildFila('Código de barras', _producto!.codigoBarras!),
                _buildFila('Stock mínimo', '${_producto!.stockMinimo} unidades'),
                _buildFila('Valor en inventario', '€${_producto!.valorInventario.toStringAsFixed(2)}'),
              ]),
            ),

            if (_producto!.descripcion != null && _producto!.descripcion!.isNotEmpty) ...[
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: _buildSeccion('Descripción', [Text(_producto!.descripcion!)]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAccionRapida(IconData icono, String texto, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: color),
            const SizedBox(width: 8),
            Text(texto, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccion(String titulo, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: TemaApp.sombraSuave,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: TextStyle(color: TemaApp.colorTextoSecundario)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _mostrarDialogoStock(bool agregar) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(agregar ? 'Agregar stock' : 'Reducir stock'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Cantidad'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final cantidad = int.tryParse(controller.text) ?? 0;
              if (cantidad > 0) {
                await context.read<ServicioProductos>().actualizarStock(
                  widget.idProducto,
                  agregar ? cantidad : -cantidad,
                );
                if (mounted) {
                  Navigator.pop(context);
                  _cargarProducto();
                }
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _eliminarProducto() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: const Text('¿Estás seguro de eliminar este producto?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ServicioProductos>().eliminarProducto(widget.idProducto);
              if (mounted) context.pop();
            },
            child: Text('Eliminar', style: TextStyle(color: TemaApp.colorError)),
          ),
        ],
      ),
    );
  }
}
