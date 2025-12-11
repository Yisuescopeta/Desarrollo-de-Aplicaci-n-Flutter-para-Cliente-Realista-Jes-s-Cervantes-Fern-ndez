// Pantalla Principal
// Shell con navegación inferior y drawer lateral

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../servicios/servicio_alertas.dart';
import '../../componentes/drawer_lateral.dart';

class PantallaPrincipal extends StatefulWidget {
  final Widget child;
  
  const PantallaPrincipal({super.key, required this.child});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _indiceActual = 0;

  final List<_ItemNavegacion> _items = [
    _ItemNavegacion(
      ruta: '/',
      icono: Icons.dashboard_rounded,
      iconoActivo: Icons.dashboard_rounded,
      etiqueta: 'Dashboard',
    ),
    _ItemNavegacion(
      ruta: '/ventas',
      icono: Icons.point_of_sale_outlined,
      iconoActivo: Icons.point_of_sale_rounded,
      etiqueta: 'Ventas',
    ),
    _ItemNavegacion(
      ruta: '/gastos',
      icono: Icons.receipt_long_outlined,
      iconoActivo: Icons.receipt_long_rounded,
      etiqueta: 'Gastos',
    ),
    _ItemNavegacion(
      ruta: '/productos',
      icono: Icons.inventory_2_outlined,
      iconoActivo: Icons.inventory_2_rounded,
      etiqueta: 'Productos',
    ),
    _ItemNavegacion(
      ruta: '/reportes',
      icono: Icons.analytics_outlined,
      iconoActivo: Icons.analytics_rounded,
      etiqueta: 'Reportes',
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Usar addPostFrameCallback para evitar llamar setState durante el build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _actualizarIndice();
      }
    });
  }

  void _actualizarIndice() {
    final ubicacion = GoRouterState.of(context).matchedLocation;
    for (int i = 0; i < _items.length; i++) {
      if (ubicacion == _items[i].ruta || 
          (ubicacion.startsWith(_items[i].ruta) && _items[i].ruta != '/')) {
        if (_indiceActual != i) {
          setState(() => _indiceActual = i);
        }
        break;
      }
    }
  }

  void _navegarA(int index) {
    if (_indiceActual != index) {
      context.go(_items[index].ruta);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertasService = context.watch<ServicioAlertas>();
    final cantidadAlertas = alertasService.cantidadNoLeidas;

    return Scaffold(
      drawer: const DrawerLateral(),
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final activo = _indiceActual == index;
                
                return _buildItemNavegacion(
                  item: item,
                  activo: activo,
                  onTap: () => _navegarA(index),
                );
              }),
            ),
          ),
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildItemNavegacion({
    required _ItemNavegacion item,
    required bool activo,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: activo ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: activo 
              ? TemaApp.colorPrimario.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              activo ? item.iconoActivo : item.icono,
              color: activo 
                  ? TemaApp.colorPrimario 
                  : TemaApp.colorTextoSecundario,
              size: 24,
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 11,
                fontWeight: activo ? FontWeight.w600 : FontWeight.w500,
                color: activo 
                    ? TemaApp.colorPrimario 
                    : TemaApp.colorTextoSecundario,
              ),
              child: Text(item.etiqueta),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _buildFAB() {
    // Ruta actual en GoRouter
    final ubicacion = GoRouterState.of(context).matchedLocation;
    // Ruta asociada al item de navegación activo
    final rutaActual = _items[_indiceActual].ruta;

    // Subrutas donde nunca debe aparecer el FAB
    final esPantallaNuevoODetalle =
        ubicacion.contains('/nueva') ||
        ubicacion.contains('/nuevo') ||
        ubicacion.contains('/detalle') ||
        RegExp(r'/[a-f0-9-]{36}').hasMatch(ubicacion);

    if (esPantallaNuevoODetalle) {
      return null;
    }

    // FAB para ventas cuando la pestaña activa es Ventas y estamos en la lista
    if (rutaActual == '/ventas' && ubicacion.startsWith('/ventas')) {
      return FloatingActionButton.extended(
        onPressed: () => context.push('/ventas/nueva'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva Venta'),
      );
    }
    
    // FAB para gastos cuando la pestaña activa es Gastos y estamos en la lista
    if (rutaActual == '/gastos' && ubicacion.startsWith('/gastos')) {
      return FloatingActionButton.extended(
        onPressed: () => context.push('/gastos/nuevo'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo Gasto'),
      );
    }
    
    return null;
  }
}

class _ItemNavegacion {
  final String ruta;
  final IconData icono;
  final IconData iconoActivo;
  final String etiqueta;

  _ItemNavegacion({
    required this.ruta,
    required this.icono,
    required this.iconoActivo,
    required this.etiqueta,
  });
}
