// Servicio de Gastos
// Maneja el CRUD de gastos y estadísticas

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modelos/gasto.dart';
import '../modelos/metodo_pago.dart';
import '../configuracion/constantes.dart';

/// Servicio para gestionar gastos
class ServicioGastos extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Gasto> _gastos = [];
  List<Gasto> _gastosHoy = [];
  bool _cargando = false;
  String? _error;
  List<MetodoPago> _metodosPago = [];

  // Estadísticas
  double _gastosTotalHoy = 0;
  double _gastosTotalMes = 0;
  int _cantidadGastosHoy = 0;
  int _cantidadGastosMes = 0;

  // Getters
  List<Gasto> get gastos => _gastos;
  List<Gasto> get gastosHoy => _gastosHoy;
  bool get cargando => _cargando;
  String? get error => _error;
  List<MetodoPago> get metodosPago => _metodosPago;

  double get gastosTotalHoy => _gastosTotalHoy;
  double get gastosTotalMes => _gastosTotalMes;
  int get cantidadGastosHoy => _cantidadGastosHoy;
  int get cantidadGastosMes => _cantidadGastosMes;

  /// Cargar gastos con filtros
  Future<void> cargarGastos({
    DateTime? fechaInicio,
    DateTime? fechaFin,
    String? categoria,
    int limite = 50,
  }) async {
    try {
      _cargando = true;
      _error = null;
      // No notificar aquí para evitar setState durante build

      var query = _supabase
          .from(Constantes.tablaGastos)
          .select('*, metodos_pago(*), usuarios(*)');

      if (fechaInicio != null) {
        query = query.gte('fecha', fechaInicio.toIso8601String());
      }
      if (fechaFin != null) {
        query = query.lte('fecha', fechaFin.toIso8601String());
      }
      if (categoria != null) {
        query = query.eq('categoria', categoria);
      }

      final response = await query
          .order('fecha', ascending: false)
          .limit(limite);

      _gastos = (response as List)
          .map((json) => Gasto.fromJson(json))
          .toList();

      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Cargar gastos del día
  Future<void> cargarGastosHoy() async {
    try {
      final hoy = DateTime.now();
      final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
      final finHoy = inicioHoy.add(const Duration(days: 1));

      final response = await _supabase
          .from(Constantes.tablaGastos)
          .select('*, metodos_pago(*)')
          .gte('fecha', inicioHoy.toIso8601String())
          .lt('fecha', finHoy.toIso8601String())
          .order('fecha', ascending: false);

      _gastosHoy = (response as List)
          .map((json) => Gasto.fromJson(json))
          .toList();

      _gastosTotalHoy = _gastosHoy.fold(0.0, (sum, g) => sum + g.importeTotal);
      _cantidadGastosHoy = _gastosHoy.length;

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
          .from(Constantes.tablaGastos)
          .select('importe, cantidad')
          .gte('fecha', inicioMes.toIso8601String())
          .lt('fecha', finMes.toIso8601String());

      final gastosMes = response as List;
      _gastosTotalMes = gastosMes.fold(0.0, (sum, g) {
        final importe = (g['importe'] as num).toDouble();
        final cantidad = g['cantidad'] as int? ?? 1;
        return sum + (importe * cantidad);
      });
      _cantidadGastosMes = gastosMes.length;

      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  /// Cargar métodos de pago disponibles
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

  /// Obtener gasto por ID
  Future<Gasto?> obtenerGasto(String id) async {
    try {
      final response = await _supabase
          .from(Constantes.tablaGastos)
          .select('*, metodos_pago(*), usuarios(*)')
          .eq('id', id)
          .single();

      return Gasto.fromJson(response);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  /// Crear nuevo gasto
  Future<Gasto?> crearGasto({
    required double importe,
    required String descripcion,
    int cantidad = 1,
    required String metodoPagoId,
    String? categoria,
    String? comentarios,
    File? foto,
    required String usuarioId,
  }) async {
    try {
      _cargando = true;
      notifyListeners();

      String? fotoUrl;

      // Subir foto si existe
      if (foto != null) {
        fotoUrl = await _subirFoto(foto);
      }

      final response = await _supabase
          .from(Constantes.tablaGastos)
          .insert({
            'fecha': DateTime.now().toIso8601String(),
            'importe': importe,
            'descripcion': descripcion,
            'cantidad': cantidad,
            'metodo_pago_id': metodoPagoId,
            'categoria': categoria,
            'comentarios': comentarios,
            'foto_url': fotoUrl,
            'usuario_id': usuarioId,
          })
          .select('*, metodos_pago(*)')
          .single();

      final nuevoGasto = Gasto.fromJson(response);
      _gastos.insert(0, nuevoGasto);

      await cargarGastosHoy();
      await cargarEstadisticasMes();

      _cargando = false;
      notifyListeners();
      return nuevoGasto;
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Subir foto del gasto
  Future<String?> _subirFoto(File foto) async {
    try {
      final fileName = 'gastos/${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      await _supabase.storage
          .from('imagenes')
          .upload(fileName, foto);

      final url = _supabase.storage
          .from('imagenes')
          .getPublicUrl(fileName);

      return url;
    } catch (e) {
      debugPrint('Error subiendo foto: $e');
      return null;
    }
  }

  /// Actualizar gasto
  Future<bool> actualizarGasto(Gasto gasto, {File? nuevaFoto}) async {
    try {
      _cargando = true;
      notifyListeners();

      String? fotoUrl = gasto.fotoUrl;

      // Subir nueva foto si existe
      if (nuevaFoto != null) {
        fotoUrl = await _subirFoto(nuevaFoto);
      }

      await _supabase
          .from(Constantes.tablaGastos)
          .update({
            'importe': gasto.importe,
            'descripcion': gasto.descripcion,
            'cantidad': gasto.cantidad,
            'metodo_pago_id': gasto.metodoPagoId,
            'categoria': gasto.categoria,
            'comentarios': gasto.comentarios,
            'foto_url': fotoUrl,
          })
          .eq('id', gasto.id);

      // Actualizar en la lista local
      final index = _gastos.indexWhere((g) => g.id == gasto.id);
      if (index != -1) {
        _gastos[index] = gasto.copyWith(fotoUrl: fotoUrl);
      }

      await cargarGastosHoy();
      await cargarEstadisticasMes();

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

  /// Eliminar gasto
  Future<bool> eliminarGasto(String id) async {
    try {
      await _supabase
          .from(Constantes.tablaGastos)
          .delete()
          .eq('id', id);

      _gastos.removeWhere((g) => g.id == id);
      
      await cargarGastosHoy();
      await cargarEstadisticasMes();
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Obtener gastos por categoría para reportes
  Future<List<Map<String, dynamic>>> obtenerGastosPorCategoria(
    DateTime inicio,
    DateTime fin,
  ) async {
    try {
      final response = await _supabase
          .from(Constantes.tablaGastos)
          .select('categoria, importe, cantidad')
          .gte('fecha', inicio.toIso8601String())
          .lte('fecha', fin.toIso8601String());

      // Agrupar por categoría
      final Map<String, double> categorias = {};
      for (final gasto in response as List) {
        final categoria = gasto['categoria'] as String? ?? 'Sin categoría';
        final importe = (gasto['importe'] as num).toDouble();
        final cantidad = gasto['cantidad'] as int? ?? 1;
        categorias[categoria] = (categorias[categoria] ?? 0) + (importe * cantidad);
      }

      return categorias.entries
          .map((e) => {'categoria': e.key, 'total': e.value})
          .toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  /// Obtener gastos por día para reportes
  Future<List<Map<String, dynamic>>> obtenerGastosPorDia(
    DateTime inicio,
    DateTime fin,
  ) async {
    try {
      final response = await _supabase
          .from('vista_gastos_diarios')
          .select()
          .gte('fecha', inicio.toIso8601String().split('T')[0])
          .lte('fecha', fin.toIso8601String().split('T')[0])
          .order('fecha');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  /// Categorías predefinidas de gastos
  List<String> get categoriasPredefinidas => [
    'Suministros',
    'Nóminas',
    'Alquiler',
    'Marketing',
    'Transporte',
    'Mantenimiento',
    'Tecnología',
    'Otros',
  ];

  /// Obtener totales de gastos de los últimos 7 días agrupados por día
  Future<List<double>> obtenerGastosUltimos7Dias() async {
    try {
      final ahora = DateTime.now();
      final hace7Dias = ahora.subtract(const Duration(days: 6));
      
      // Inicializar lista con 7 días en 0
      final List<double> gastosPorDia = List.filled(7, 0.0);
      
      final response = await _supabase
          .from(Constantes.tablaGastos)
          .select('fecha, importe, cantidad')
          .gte('fecha', DateTime(hace7Dias.year, hace7Dias.month, hace7Dias.day).toIso8601String())
          .lte('fecha', ahora.toIso8601String());

      for (final gasto in response as List) {
        final fechaGasto = DateTime.parse(gasto['fecha'] as String);
        final diasDesdeInicio = fechaGasto.difference(DateTime(hace7Dias.year, hace7Dias.month, hace7Dias.day)).inDays;
        if (diasDesdeInicio >= 0 && diasDesdeInicio < 7) {
          final importe = (gasto['importe'] as num).toDouble();
          final cantidad = gasto['cantidad'] as int? ?? 1;
          gastosPorDia[diasDesdeInicio] += importe * cantidad;
        }
      }
      
      return gastosPorDia;
    } catch (e) {
      _error = e.toString();
      return List.filled(7, 0.0);
    }
  }

  /// Suscribirse a cambios en tiempo real
  void suscribirCambios() {
    _supabase
        .from(Constantes.tablaGastos)
        .stream(primaryKey: ['id'])
        .listen((data) {
          cargarGastosHoy();
          cargarEstadisticasMes();
        });
  }

  /// Limpiar error
  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}
