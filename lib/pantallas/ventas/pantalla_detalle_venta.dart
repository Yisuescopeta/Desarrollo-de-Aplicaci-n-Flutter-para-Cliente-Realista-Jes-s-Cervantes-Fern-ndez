// Pantalla Detalle Venta
// Muestra los detalles de una venta específica

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_ventas.dart';
import '../../modelos/venta.dart';
import '../../componentes/shimmer_lista.dart';

class PantallaDetalleVenta extends StatefulWidget {
  final String idVenta;

  const PantallaDetalleVenta({super.key, required this.idVenta});

  @override
  State<PantallaDetalleVenta> createState() => _PantallaDetalleVentaState();
}

class _PantallaDetalleVentaState extends State<PantallaDetalleVenta> {
  Venta? _venta;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarVenta();
  }

  Future<void> _cargarVenta() async {
    final venta = await context.read<ServicioVentas>().obtenerVenta(widget.idVenta);
    setState(() {
      _venta = venta;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de Venta')),
        body: const ShimmerLista(),
      );
    }

    if (_venta == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de Venta')),
        body: const Center(child: Text('Venta no encontrada')),
      );
    }

    final formatoFecha = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(_venta!.numeroVenta ?? 'Venta'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {},
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'imprimir',
                child: Row(
                  children: [
                    Icon(Icons.print_rounded),
                    SizedBox(width: 12),
                    Text('Imprimir'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'cancelar',
                child: Row(
                  children: [
                    Icon(Icons.cancel_rounded, color: TemaApp.colorError),
                    SizedBox(width: 12),
                    Text('Cancelar venta', style: TextStyle(color: TemaApp.colorError)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'cancelar') _cancelarVenta();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera con estado y total
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: TemaApp.gradientePrimario,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _venta!.estadoFormateado,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          formatoFecha.format(_venta!.fecha),
                          style: TextStyle(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _venta!.totalFormateado(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_venta!.cantidadTotal} productos',
                      style: TextStyle(color: Colors.white.withOpacity(0.9)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Información de pago
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: _buildSeccion(
                'Información de Pago',
                [
                  _buildFila('Método de pago', _venta!.nombreMetodoPago),
                  _buildFila('Subtotal', '€${_venta!.subtotal.toStringAsFixed(2)}'),
                  if (_venta!.descuento > 0)
                    _buildFila('Descuento', '-€${_venta!.descuento.toStringAsFixed(2)}'),
                  if (_venta!.impuestos > 0)
                    _buildFila('Impuestos', '€${_venta!.impuestos.toStringAsFixed(2)}'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Productos
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: _buildSeccion(
                'Productos',
                _venta!.detalles.map((detalle) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: TemaApp.colorPrimario.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.inventory_2_rounded, color: TemaApp.colorPrimario),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detalle.nombreProducto,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${detalle.cantidad} x ${detalle.precioFormateado()}',
                              style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        detalle.subtotalFormateado(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )).toList(),
              ),
            ),

            if (_venta!.comentarios != null && _venta!.comentarios!.isNotEmpty) ...[
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: _buildSeccion(
                  'Comentarios',
                  [Text(_venta!.comentarios!)],
                ),
              ),
            ],

            const SizedBox(height: 100),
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
          Text(
            titulo,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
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

  void _cancelarVenta() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar venta'),
        content: const Text('¿Estás seguro de cancelar esta venta? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final exito = await context.read<ServicioVentas>().cancelarVenta(widget.idVenta);
              if (exito && mounted) {
                context.pop();
              }
            },
            child: Text('Sí, cancelar', style: TextStyle(color: TemaApp.colorError)),
          ),
        ],
      ),
    );
  }
}
