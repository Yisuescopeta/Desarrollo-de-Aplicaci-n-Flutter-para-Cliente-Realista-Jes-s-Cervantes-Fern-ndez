// Proveedor de Tema
// Gestiona el modo claro/oscuro de la aplicación

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Proveedor para gestionar el tema de la aplicación
class ProveedorTema extends ChangeNotifier {
  static const String _clavePreferencia = 'modo_tema';
  
  ThemeMode _modoTema = ThemeMode.dark;
  
  ThemeMode get modoTema => _modoTema;
  bool get esOscuro => _modoTema == ThemeMode.dark;
  
  ProveedorTema() {
    _cargarPreferencia();
  }
  
  /// Cargar preferencia guardada
  Future<void> _cargarPreferencia() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString(_clavePreferencia);
    
    if (valor == 'light') {
      _modoTema = ThemeMode.light;
    } else if (valor == 'system') {
      _modoTema = ThemeMode.system;
    } else {
      _modoTema = ThemeMode.dark;  // Dark por defecto
    }
    notifyListeners();
  }
  
  /// Cambiar tema
  Future<void> cambiarTema(ThemeMode modo) async {
    _modoTema = modo;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    String valor = 'light';
    if (modo == ThemeMode.dark) valor = 'dark';
    if (modo == ThemeMode.system) valor = 'system';
    await prefs.setString(_clavePreferencia, valor);
  }
  
  /// Alternar entre claro y oscuro
  Future<void> alternarTema() async {
    await cambiarTema(esOscuro ? ThemeMode.light : ThemeMode.dark);
  }
}
