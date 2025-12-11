// Servicio de Productos
// Maneja el CRUD de productos del catálogo

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modelos/producto.dart';
import '../configuracion/constantes.dart';

/// Servicio para gestionar productos
class ServicioProductos extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Producto> _productos = [];
  List<Producto> _productosStockBajo = [];
  bool _cargando = false;
  String? _error;

  // Getters
  List<Producto> get productos => _productos;
  List<Producto> get productosStockBajo => _productosStockBajo;
  bool get cargando => _cargando;
  String? get error => _error;
  
  int get totalProductos => _productos.length;
  int get productosActivos => _productos.where((p) => p.activo).length;
  double get valorInventario => 
      _productos.fold(0.0, (sum, p) => sum + p.valorInventario);

  /// Cargar todos los productos
  Future<void> cargarProductos() async {
    try {
      _cargando = true;
      _error = null;
      // No notificar aquí para evitar setState durante build

      final response = await _supabase
          .from(Constantes.tablaProductos)
          .select('*, categorias(*)')
          .eq('activo', true)
          .order('nombre');

      _productos = (response as List)
          .map((json) => Producto.fromJson(json))
          .toList();

      // Filtrar productos con stock bajo
      _productosStockBajo = _productos.where((p) => p.stockBajo).toList();

      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Obtener producto por ID
  Future<Producto?> obtenerProducto(String id) async {
    try {
      final response = await _supabase
          .from(Constantes.tablaProductos)
          .select('*, categorias(*)')
          .eq('id', id)
          .single();

      return Producto.fromJson(response);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  /// Buscar producto por código de barras
  Future<Producto?> buscarPorCodigoBarras(String codigo) async {
    try {
      final response = await _supabase
          .from(Constantes.tablaProductos)
          .select('*, categorias(*)')
          .eq('codigo_barras', codigo)
          .maybeSingle();

      if (response != null) {
        return Producto.fromJson(response);
      }
      return null;
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  /// Buscar productos por nombre
  List<Producto> buscarPorNombre(String query) {
    if (query.isEmpty) return _productos;
    
    final queryLower = query.toLowerCase();
    return _productos.where((p) => 
        p.nombre.toLowerCase().contains(queryLower) ||
        (p.descripcion?.toLowerCase().contains(queryLower) ?? false) ||
        (p.codigoBarras?.contains(query) ?? false)
    ).toList();
  }

  /// Filtrar productos por categoría
  List<Producto> filtrarPorCategoria(String? categoriaId) {
    if (categoriaId == null) return _productos;
    return _productos.where((p) => p.categoriaId == categoriaId).toList();
  }

  /// Crear nuevo producto
  Future<Producto?> crearProducto({
    required String nombre,
    String? descripcion,
    required double precio,
    double? costo,
    int stock = 0,
    int stockMinimo = 5,
    String? codigoBarras,
    String? categoriaId,
    String? imagenUrl,
    String? createdBy,
  }) async {
    try {
      _cargando = true;
      notifyListeners();

      final response = await _supabase
          .from(Constantes.tablaProductos)
          .insert({
            'nombre': nombre,
            'descripcion': descripcion,
            'precio': precio,
            'costo': costo ?? 0,
            'stock': stock,
            'stock_minimo': stockMinimo,
            'codigo_barras': codigoBarras,
            'categoria_id': categoriaId,
            'imagen_url': imagenUrl,
            'activo': true,
            'created_by': createdBy,
          })
          .select('*, categorias(*)')
          .single();

      final nuevoProducto = Producto.fromJson(response);
      _productos.add(nuevoProducto);
      
      _cargando = false;
      notifyListeners();
      return nuevoProducto;
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Actualizar producto
  Future<bool> actualizarProducto(Producto producto) async {
    try {
      _cargando = true;
      notifyListeners();

      await _supabase
          .from(Constantes.tablaProductos)
          .update({
            'nombre': producto.nombre,
            'descripcion': producto.descripcion,
            'precio': producto.precio,
            'costo': producto.costo,
            'stock': producto.stock,
            'stock_minimo': producto.stockMinimo,
            'codigo_barras': producto.codigoBarras,
            'categoria_id': producto.categoriaId,
            'imagen_url': producto.imagenUrl,
            'activo': producto.activo,
          })
          .eq('id', producto.id);

      // Actualizar en la lista local
      final index = _productos.indexWhere((p) => p.id == producto.id);
      if (index != -1) {
        _productos[index] = producto;
      }

      _cargando = false;
      notifyListeners();
      return true;
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Actualizar stock de producto
  Future<bool> actualizarStock(String productoId, int cantidad) async {
    try {
      final producto = _productos.firstWhere((p) => p.id == productoId);
      final nuevoStock = producto.stock + cantidad;

      await _supabase
          .from(Constantes.tablaProductos)
          .update({'stock': nuevoStock})
          .eq('id', productoId);

      // Actualizar en la lista local
      final index = _productos.indexWhere((p) => p.id == productoId);
      if (index != -1) {
        _productos[index] = producto.copyWith(stock: nuevoStock);
        _productosStockBajo = _productos.where((p) => p.stockBajo).toList();
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Eliminar producto (soft delete)
  Future<bool> eliminarProducto(String id) async {
    try {
      await _supabase
          .from(Constantes.tablaProductos)
          .update({'activo': false})
          .eq('id', id);

      _productos.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Suscribirse a cambios en tiempo real
  void suscribirCambios() {
    _supabase
        .from(Constantes.tablaProductos)
        .stream(primaryKey: ['id'])
        .listen((data) {
          cargarProductos();
        });
  }

  /// Limpiar error
  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}
