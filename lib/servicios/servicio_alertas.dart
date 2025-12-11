// Servicio de Alertas
// Maneja las alertas y notificaciones del sistema

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modelos/alerta.dart';
import '../configuracion/constantes.dart';

/// Servicio para gestionar alertas
class ServicioAlertas extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Alerta> _alertas = [];
  bool _cargando = false;
  String? _error;

  // Getters
  List<Alerta> get alertas => _alertas;
  List<Alerta> get alertasNoLeidas => _alertas.where((a) => !a.leida).toList();
  int get cantidadNoLeidas => alertasNoLeidas.length;
  bool get cargando => _cargando;
  String? get error => _error;

  /// Cargar alertas del usuario
  Future<void> cargarAlertas({String? usuarioId, int limite = 50}) async {
    try {
      _cargando = true;
      _error = null;
      notifyListeners();

      var query = _supabase.from(Constantes.tablaAlertas).select();
      
      if (usuarioId != null) {
        query = query.or('usuario_id.eq.$usuarioId,usuario_id.is.null');
      }

      final response = await query.order('created_at', ascending: false).limit(limite);

      _alertas = (response as List).map((json) => Alerta.fromJson(json)).toList();
      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Marcar alerta como leída
  Future<bool> marcarComoLeida(String alertaId) async {
    try {
      await _supabase.from(Constantes.tablaAlertas).update({'leida': true}).eq('id', alertaId);
      final index = _alertas.indexWhere((a) => a.id == alertaId);
      if (index != -1) {
        _alertas[index] = _alertas[index].copyWith(leida: true);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Marcar todas como leídas
  Future<bool> marcarTodasComoLeidas() async {
    try {
      final ids = alertasNoLeidas.map((a) => a.id).toList();
      if (ids.isEmpty) return true;
      
      await _supabase.from(Constantes.tablaAlertas).update({'leida': true}).inFilter('id', ids);
      _alertas = _alertas.map((a) => a.copyWith(leida: true)).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Eliminar alerta
  Future<bool> eliminarAlerta(String id) async {
    try {
      await _supabase.from(Constantes.tablaAlertas).delete().eq('id', id);
      _alertas.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Suscribirse a nuevas alertas en tiempo real
  void suscribirAlertas(String? usuarioId) {
    _supabase.from(Constantes.tablaAlertas).stream(primaryKey: ['id']).listen((data) {
      cargarAlertas(usuarioId: usuarioId);
    });
  }

  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}
