// Pantalla Nueva Venta
// Crear una nueva venta con carrito de productos

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_ventas.dart';
import '../../servicios/servicio_productos.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../modelos/producto.dart';
import '../../modelos/metodo_pago.dart';
import '../../componentes/boton_primario.dart';
import '../../componentes/selector_producto.dart';
import '../../componentes/item_carrito.dart';

class PantallaNuevaVenta extends StatefulWidget {
  const PantallaNuevaVenta({super.key});

  @override
  State<PantallaNuevaVenta> createState() => _PantallaNuevaVentaState();
}

class _PantallaNuevaVentaState extends State<PantallaNuevaVenta> {
  String? _metodoPagoId;
  final _comentariosController = TextEditingController();
  List<MetodoPago> _metodosPago = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cargarDatos();
      }
    });
  }

  Future<void> _cargarDatos() async {
    final productosService = context.read<ServicioProductos>();
    // Cargar métodos de pago (simulado)
    final ventasService = context.read<ServicioVentas>();

    await productosService.cargarProductos();
    await ventasService.cargarMetodosPago();

    if (!mounted) return;
    setState(() {
      _metodosPago = ventasService.metodosPago;
      if (_metodosPago.isNotEmpty) {
        _metodoPagoId ??= _metodosPago.first.id;
      }
    });
  }

  @override
  void dispose() {
    _comentariosController.dispose();
    super.dispose();
  }

  Future<void> _completarVenta() async {
    if (_metodoPagoId == null) {
      _mostrarError('Selecciona un método de pago');
      return;
    }

    final ventasService = context.read<ServicioVentas>();
    final authService = context.read<ServicioAutenticacion>();

    if (ventasService.carritoVacio) {
      _mostrarError('Agrega productos al carrito');
      return;
    }

    // Verificar que el usuario esté autenticado
    if (authService.usuarioActual == null) {
      _mostrarError('Sesión expirada. Por favor, vuelve a iniciar sesión.');
      return;
    }

    final venta = await ventasService.crearVenta(
      metodoPagoId: _metodoPagoId!,
      comentarios: _comentariosController.text,
      usuarioId: authService.usuarioActual!.id,
    );

    if (venta != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Venta ${venta.numeroVenta} creada'),
          backgroundColor: TemaApp.colorExito,
        ),
      );
      context.pop();
    } else if (mounted) {
      _mostrarError(ventasService.error ?? 'Error al crear la venta');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: TemaApp.colorError),
    );
  }

  void _agregarProducto() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SelectorProducto(
          scrollController: scrollController,
          onSeleccionar: (producto) {
            context.read<ServicioVentas>().agregarAlCarrito(producto);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ventasService = context.watch<ServicioVentas>();
    final carrito = ventasService.carrito;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Venta'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            if (carrito.isNotEmpty) {
              _mostrarConfirmacionSalir();
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: Column(
        children: [
          // Lista de productos en el carrito
          Expanded(
            child: carrito.isEmpty
                ? _buildCarritoVacio()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: carrito.length,
                    itemBuilder: (context, index) {
                      final item = carrito[index];
                      return FadeInUp(
                        delay: Duration(milliseconds: index * 50),
                        child: ItemCarritoWidget(
                          item: item,
                          onCantidadCambiada: (cantidad) {
                            ventasService.actualizarCantidadCarrito(
                              item.producto.id,
                              cantidad,
                            );
                          },
                          onEliminar: () {
                            ventasService.eliminarDelCarrito(item.producto.id);
                          },
                        ),
                      );
                    },
                  ),
          ),
          
          // Panel inferior con totales y botones
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Método de pago
                  Row(
                    children: [
                      const Text('Método de pago:'),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _metodoPagoId,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: _metodosPago.map((m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(m.nombre),
                          )).toList(),
                          onChanged: (v) => setState(() => _metodoPagoId = v),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Resumen
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ventasService.itemsEnCarrito} productos',
                        style: TextStyle(color: TemaApp.colorTextoSecundario),
                      ),
                      Text(
                        'Total: €${ventasService.totalCarrito.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: TemaApp.colorPrimario,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Botones
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _agregarProducto,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Agregar'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: BotonPrimario(
                          texto: 'Completar Venta',
                          onPressed: carrito.isEmpty ? null : _completarVenta,
                          cargando: ventasService.cargando,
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
    );
  }

  Widget _buildCarritoVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: TemaApp.colorTextoSecundario.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Carrito vacío',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: TemaApp.colorTextoSecundario,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega productos para comenzar',
            style: TextStyle(color: TemaApp.colorTextoSecundario),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _agregarProducto,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Agregar Producto'),
          ),
        ],
      ),
    );
  }

  void _mostrarConfirmacionSalir() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Descartar venta?'),
        content: const Text('Se perderán los productos del carrito.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<ServicioVentas>().vaciarCarrito();
              Navigator.pop(context);
              context.pop();
            },
            child: Text(
              'Descartar',
              style: TextStyle(color: TemaApp.colorError),
            ),
          ),
        ],
      ),
    );
  }
}
