// Servicio de Ventas
// Maneja el CRUD de ventas y estadísticas

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modelos/venta.dart';
import '../modelos/detalle_venta.dart';
import '../modelos/producto.dart';
import '../modelos/metodo_pago.dart';
import '../configuracion/constantes.dart';

/// Item del carrito para crear venta
class ItemCarrito {
  final Producto producto;
  int cantidad;
  double descuento;

  ItemCarrito({
    required this.producto,
    this.cantidad = 1,
    this.descuento = 0,
  });

  double get subtotal => (producto.precio * cantidad) - descuento;
}

/// Servicio para gestionar ventas
class ServicioVentas extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Venta> _ventas = [];
  List<Venta> _ventasHoy = [];
  List<ItemCarrito> _carrito = [];
  bool _cargando = false;
  String? _error;
  List<MetodoPago> _metodosPago = [];

  // Estadísticas
  double _ventasTotalHoy = 0;
  double _ventasTotalMes = 0;
  int _cantidadVentasHoy = 0;
  int _cantidadVentasMes = 0;

  // Getters
  List<Venta> get ventas => _ventas;
  List<Venta> get ventasHoy => _ventasHoy;
  List<ItemCarrito> get carrito => _carrito;
  bool get cargando => _cargando;
  String? get error => _error;
  List<MetodoPago> get metodosPago => _metodosPago;
  
  double get ventasTotalHoy => _ventasTotalHoy;
  double get ventasTotalMes => _ventasTotalMes;
  int get cantidadVentasHoy => _cantidadVentasHoy;
  int get cantidadVentasMes => _cantidadVentasMes;
  
  int get itemsEnCarrito => 
      _carrito.fold(0, (sum, item) => sum + item.cantidad);
  double get totalCarrito => 
      _carrito.fold(0.0, (sum, item) => sum + item.subtotal);
  bool get carritoVacio => _carrito.isEmpty;

  /// Cargar ventas con filtros
  Future<void> cargarVentas({
    DateTime? fechaInicio,
    DateTime? fechaFin,
    int limite = 50,
  }) async {
    try {
      _cargando = true;
      _error = null;
      // No notificar aquí para evitar setState durante build

      var query = _supabase
          .from(Constantes.tablaVentas)
          .select('*, metodos_pago(*), usuarios(*), detalle_ventas(*, productos(*))');

      if (fechaInicio != null) {
        query = query.gte('fecha', fechaInicio.toIso8601String());
      }
      if (fechaFin != null) {
        query = query.lte('fecha', fechaFin.toIso8601String());
      }

      final response = await query
          .order('fecha', ascending: false)
          .limit(limite);

      _ventas = (response as List)
          .map((json) => Venta.fromJson(json))
          .toList();

      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Cargar ventas del día
  Future<void> cargarVentasHoy() async {
    try {
      final hoy = DateTime.now();
      final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
      final finHoy = inicioHoy.add(const Duration(days: 1));

      final response = await _supabase
          .from(Constantes.tablaVentas)
          .select('*, metodos_pago(*)')
          .gte('fecha', inicioHoy.toIso8601String())
          .lt('fecha', finHoy.toIso8601String())
          .eq('estado', 'completada')
          .order('fecha', ascending: false);

      _ventasHoy = (response as List)
          .map((json) => Venta.fromJson(json))
          .toList();

      _ventasTotalHoy = _ventasHoy.fold(0.0, (sum, v) => sum + v.total);
      _cantidadVentasHoy = _ventasHoy.length;

      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  /// Cargar estadísticas del mes
  Future<void> cargarEstadisticasMes() async {
    try {
      final ahora = DateTime.now();
      final inicioMes = DateTime(ahora.year, ahora.month, 1);
      final finMes = DateTime(ahora.year, ahora.month + 1, 1);

      final response = await _supabase
          .from(Constantes.tablaVentas)
          .select('total')
          .gte('fecha', inicioMes.toIso8601String())
          .lt('fecha', finMes.toIso8601String())
          .eq('estado', 'completada');

      final ventasMes = response as List;
      _ventasTotalMes = ventasMes.fold(0.0, (sum, v) => sum + (v['total'] as num).toDouble());
      _cantidadVentasMes = ventasMes.length;

      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  /// Obtener venta por ID
  Future<Venta?> obtenerVenta(String id) async {
    try {
      final response = await _supabase
          .from(Constantes.tablaVentas)
          .select('*, metodos_pago(*), usuarios(*), detalle_ventas(*, productos(*))')
          .eq('id', id)
          .single();

      return Venta.fromJson(response);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  /// Cargar métodos de pago
  Future<void> cargarMetodosPago() async {
    try {
      final response = await _supabase
          .from(Constantes.tablaMetodosPago)
          .select()
          .eq('activo', true)
          .order('nombre');

      _metodosPago = (response as List)
          .map((json) => MetodoPago.fromJson(json))
          .toList();

      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // ============================================
  // GESTIÓN DEL CARRITO
  // ============================================

  /// Agregar producto al carrito
  void agregarAlCarrito(Producto producto, {int cantidad = 1}) {
    final index = _carrito.indexWhere((item) => item.producto.id == producto.id);
    
    if (index != -1) {
      _carrito[index].cantidad += cantidad;
    } else {
      _carrito.add(ItemCarrito(producto: producto, cantidad: cantidad));
    }
    
    notifyListeners();
  }

  /// Actualizar cantidad de item en carrito
  void actualizarCantidadCarrito(String productoId, int cantidad) {
    final index = _carrito.indexWhere((item) => item.producto.id == productoId);
    if (index != -1) {
      if (cantidad <= 0) {
        _carrito.removeAt(index);
      } else {
        _carrito[index].cantidad = cantidad;
      }
      notifyListeners();
    }
  }

  /// Eliminar item del carrito
  void eliminarDelCarrito(String productoId) {
    _carrito.removeWhere((item) => item.producto.id == productoId);
    notifyListeners();
  }

  /// Vaciar carrito
  void vaciarCarrito() {
    _carrito.clear();
    notifyListeners();
  }

  /// Aplicar descuento a item del carrito
  void aplicarDescuento(String productoId, double descuento) {
    final index = _carrito.indexWhere((item) => item.producto.id == productoId);
    if (index != -1) {
      _carrito[index].descuento = descuento;
      notifyListeners();
    }
  }

  // ============================================
  // CREAR VENTA
  // ============================================

  /// Crear nueva venta desde el carrito
  Future<Venta?> crearVenta({
    required String metodoPagoId,
    String? comentarios,
    required String usuarioId,
    double impuestos = 0,
    double descuentoTotal = 0,
  }) async {
    if (_carrito.isEmpty) {
      _error = 'El carrito está vacío';
      return null;
    }

    try {
      _cargando = true;
      notifyListeners();

      // Calcular totales
      final subtotal = totalCarrito;
      final total = subtotal + impuestos - descuentoTotal;

      // Crear la venta
      final ventaResponse = await _supabase
          .from(Constantes.tablaVentas)
          .insert({
            'fecha': DateTime.now().toIso8601String(),
            'subtotal': subtotal,
            'impuestos': impuestos,
            'descuento': descuentoTotal,
            'total': total,
            'metodo_pago_id': metodoPagoId,
            'comentarios': comentarios,
            'estado': 'completada',
            'usuario_id': usuarioId,
          })
          .select()
          .single();

      final ventaId = ventaResponse['id'] as String;

      // Crear detalles de la venta
      final detalles = _carrito.map((item) => ({
        'venta_id': ventaId,
        'producto_id': item.producto.id,
        'cantidad': item.cantidad,
        'precio_unitario': item.producto.precio,
        'descuento': item.descuento,
        'subtotal': item.subtotal,
      })).toList();

      await _supabase.from(Constantes.tablaDetalleVentas).insert(detalles);

      // Obtener la venta completa
      final ventaCompleta = await obtenerVenta(ventaId);

      // Limpiar carrito
      vaciarCarrito();

      // Recargar ventas del día
      await cargarVentasHoy();
      await cargarEstadisticasMes();

      _cargando = false;
      notifyListeners();
      return ventaCompleta;
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Cancelar venta
  Future<bool> cancelarVenta(String ventaId) async {
    try {
      await _supabase
          .from(Constantes.tablaVentas)
          .update({'estado': 'cancelada'})
          .eq('id', ventaId);

      // TODO: Restaurar stock de productos

      await cargarVentasHoy();
      await cargarEstadisticasMes();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Obtener ventas por rango de fechas para reportes
  Future<List<Map<String, dynamic>>> obtenerVentasPorDia(
    DateTime inicio, 
    DateTime fin,
  ) async {
    try {
      final response = await _supabase
          .from(Constantes.tablaVentas)
          .select('fecha, total')
          .gte('fecha', inicio.toIso8601String())
          .lte('fecha', fin.toIso8601String())
          .eq('estado', 'completada')
          .order('fecha');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  /// Obtener totales de ventas de los últimos 7 días agrupados por día
  Future<List<double>> obtenerVentasUltimos7Dias() async {
    try {
      final ahora = DateTime.now();
      final hace7Dias = ahora.subtract(const Duration(days: 6));
      
      // Inicializar lista con 7 días en 0
      final List<double> ventasPorDia = List.filled(7, 0.0);
      
      final response = await _supabase
          .from(Constantes.tablaVentas)
          .select('fecha, total')
          .gte('fecha', DateTime(hace7Dias.year, hace7Dias.month, hace7Dias.day).toIso8601String())
          .lte('fecha', ahora.toIso8601String())
          .eq('estado', 'completada');

      for (final venta in response as List) {
        final fechaVenta = DateTime.parse(venta['fecha'] as String);
        final diasDesdeInicio = fechaVenta.difference(DateTime(hace7Dias.year, hace7Dias.month, hace7Dias.day)).inDays;
        if (diasDesdeInicio >= 0 && diasDesdeInicio < 7) {
          ventasPorDia[diasDesdeInicio] += (venta['total'] as num).toDouble();
        }
      }
      
      return ventasPorDia;
    } catch (e) {
      _error = e.toString();
      return List.filled(7, 0.0);
    }
  }

  /// Suscribirse a cambios en tiempo real
  void suscribirCambios() {
    _supabase
        .from(Constantes.tablaVentas)
        .stream(primaryKey: ['id'])
        .listen((data) {
          cargarVentasHoy();
          cargarEstadisticasMes();
        });
  }

  /// Limpiar error
  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}
