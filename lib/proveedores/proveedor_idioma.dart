// Proveedor de Idioma
// Gestiona el idioma de la aplicación (español/inglés)

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../configuracion/traducciones.dart';

/// Proveedor para gestionar el idioma de la aplicación
class ProveedorIdioma extends ChangeNotifier {
  static const String _clavePreferencia = 'idioma';
  
  Locale _idiomaActual = const Locale('es', 'ES');
  
  Locale get idiomaActual => _idiomaActual;
  bool get esEspanol => _idiomaActual.languageCode == 'es';
  String get codigoIdioma => _idiomaActual.languageCode;
  
  ProveedorIdioma() {
    _cargarPreferencia();
  }
  
  /// Cargar preferencia guardada
  Future<void> _cargarPreferencia() async {
    final prefs = await SharedPreferences.getInstance();
    final codigo = prefs.getString(_clavePreferencia) ?? 'es';
    
    _idiomaActual = codigo == 'en' 
        ? const Locale('en', 'US') 
        : const Locale('es', 'ES');
    notifyListeners();
  }
  
  /// Cambiar idioma
  Future<void> cambiarIdioma(String codigo) async {
    _idiomaActual = codigo == 'en' 
        ? const Locale('en', 'US') 
        : const Locale('es', 'ES');
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clavePreferencia, codigo);
  }
  
  /// Alternar entre español e inglés
  Future<void> alternarIdioma() async {
    await cambiarIdioma(esEspanol ? 'en' : 'es');
  }
  
  /// Obtener texto traducido usando clave del diccionario
  String t(String clave) {
    return Traducciones.obtener(clave, codigoIdioma);
  }
  
  /// Obtener texto traducido (método alternativo con textos directos)
  String traducir(String claveEs, String claveEn) {
    return esEspanol ? claveEs : claveEn;
  }
}
