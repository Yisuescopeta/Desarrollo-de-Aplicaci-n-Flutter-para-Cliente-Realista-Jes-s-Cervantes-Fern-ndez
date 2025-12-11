// Servicio de Categorías
// Maneja el CRUD de categorías de productos

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modelos/categoria.dart';
import '../configuracion/constantes.dart';

/// Servicio para gestionar categorías
class ServicioCategorias extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Categoria> _categorias = [];
  bool _cargando = false;
  String? _error;

  // Getters
  List<Categoria> get categorias => _categorias;
  List<Categoria> get categoriasActivas => 
      _categorias.where((c) => c.activa).toList();
  bool get cargando => _cargando;
  String? get error => _error;

  /// Cargar todas las categorías
  Future<void> cargarCategorias() async {
    try {
      _cargando = true;
      _error = null;
      notifyListeners();

      final response = await _supabase
          .from(Constantes.tablaCategorias)
          .select()
          .order('nombre');

      _categorias = (response as List)
          .map((json) => Categoria.fromJson(json))
          .toList();

      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Obtener categoría por ID
  Categoria? obtenerCategoria(String id) {
    try {
      return _categorias.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Crear nueva categoría
  Future<Categoria?> crearCategoria({
    required String nombre,
    String? descripcion,
    String color = '#6366F1',
    String icono = 'category',
  }) async {
    try {
      _cargando = true;
      notifyListeners();

      final response = await _supabase
          .from(Constantes.tablaCategorias)
          .insert({
            'nombre': nombre,
            'descripcion': descripcion,
            'color': color,
            'icono': icono,
            'activa': true,
          })
          .select()
          .single();

      final nuevaCategoria = Categoria.fromJson(response);
      _categorias.add(nuevaCategoria);

      _cargando = false;
      notifyListeners();
      return nuevaCategoria;
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Actualizar categoría
  Future<bool> actualizarCategoria(Categoria categoria) async {
    try {
      _cargando = true;
      notifyListeners();

      await _supabase
          .from(Constantes.tablaCategorias)
          .update({
            'nombre': categoria.nombre,
            'descripcion': categoria.descripcion,
            'color': categoria.color,
            'icono': categoria.icono,
            'activa': categoria.activa,
          })
          .eq('id', categoria.id);

      // Actualizar en la lista local
      final index = _categorias.indexWhere((c) => c.id == categoria.id);
      if (index != -1) {
        _categorias[index] = categoria;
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

  /// Eliminar categoría (soft delete)
  Future<bool> eliminarCategoria(String id) async {
    try {
      await _supabase
          .from(Constantes.tablaCategorias)
          .update({'activa': false})
          .eq('id', id);

      _categorias.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Colores predefinidos para categorías
  List<String> get coloresPredefinidos => [
    '#6366F1', // Indigo
    '#EC4899', // Pink
    '#14B8A6', // Teal
    '#F59E0B', // Amber
    '#8B5CF6', // Violet
    '#10B981', // Emerald
    '#EF4444', // Red
    '#3B82F6', // Blue
    '#F97316', // Orange
    '#84CC16', // Lime
  ];

  /// Limpiar error
  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}
