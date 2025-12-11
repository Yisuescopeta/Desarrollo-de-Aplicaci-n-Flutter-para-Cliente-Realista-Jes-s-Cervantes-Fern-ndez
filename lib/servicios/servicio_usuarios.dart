// Servicio de Usuarios
// Maneja el CRUD de usuarios del sistema

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modelos/usuario.dart';
import '../modelos/rol.dart';
import '../configuracion/constantes.dart';

/// Servicio para gestionar usuarios
class ServicioUsuarios extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Usuario> _usuarios = [];
  List<Rol> _roles = [];
  bool _cargando = false;
  String? _error;

  // Getters
  List<Usuario> get usuarios => _usuarios;
  List<Rol> get roles => _roles;
  bool get cargando => _cargando;
  String? get error => _error;
  
  int get totalUsuarios => _usuarios.length;
  int get usuariosActivos => _usuarios.where((u) => u.activo).length;

  /// Cargar todos los usuarios
  Future<void> cargarUsuarios() async {
    try {
      _cargando = true;
      _error = null;
      notifyListeners();

      final response = await _supabase
          .from(Constantes.tablaUsuarios)
          .select('*, roles(*)')
          .order('nombre');

      _usuarios = (response as List)
          .map((json) => Usuario.fromJson(json))
          .toList();

      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Cargar roles disponibles
  Future<void> cargarRoles() async {
    try {
      final response = await _supabase
          .from(Constantes.tablaRoles)
          .select()
          .order('nombre');

      _roles = (response as List)
          .map((json) => Rol.fromJson(json))
          .toList();

      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  /// Obtener usuario por ID
  Future<Usuario?> obtenerUsuario(String id) async {
    try {
      final response = await _supabase
          .from(Constantes.tablaUsuarios)
          .select('*, roles(*)')
          .eq('id', id)
          .single();

      return Usuario.fromJson(response);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  /// Buscar usuarios por nombre o email
  List<Usuario> buscarUsuarios(String query) {
    if (query.isEmpty) return _usuarios;
    
    final queryLower = query.toLowerCase();
    return _usuarios.where((u) => 
        u.nombre.toLowerCase().contains(queryLower) ||
        u.email.toLowerCase().contains(queryLower) ||
        (u.apellido?.toLowerCase().contains(queryLower) ?? false)
    ).toList();
  }

  /// Filtrar usuarios por rol
  List<Usuario> filtrarPorRol(String? rolNombre) {
    if (rolNombre == null) return _usuarios;
    return _usuarios.where((u) => u.rol?.nombre == rolNombre).toList();
  }

  /// Crear nuevo usuario (solo para superadmin)
  Future<Usuario?> crearUsuario({
    required String email,
    required String password,
    required String nombre,
    String? apellido,
    String? telefono,
    required String rolId,
  }) async {
    try {
      _cargando = true;
      notifyListeners();

      // Crear usuario en Supabase Auth
      // Nota: Esto requiere permisos de admin en Supabase
      final authResponse = await _supabase.auth.admin.createUser(
        AdminUserAttributes(
          email: email,
          password: password,
          emailConfirm: true,
        ),
      );

      if (authResponse.user == null) {
        throw Exception('Error al crear usuario en auth');
      }

      // Crear registro en tabla usuarios
      final response = await _supabase
          .from(Constantes.tablaUsuarios)
          .insert({
            'auth_id': authResponse.user!.id,
            'email': email,
            'nombre': nombre,
            'apellido': apellido,
            'telefono': telefono,
            'rol_id': rolId,
            'activo': true,
          })
          .select('*, roles(*)')
          .single();

      final nuevoUsuario = Usuario.fromJson(response);
      _usuarios.add(nuevoUsuario);

      _cargando = false;
      notifyListeners();
      return nuevoUsuario;
    } catch (e) {
      _cargando = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Actualizar usuario
  Future<bool> actualizarUsuario(Usuario usuario) async {
    try {
      _cargando = true;
      notifyListeners();

      await _supabase
          .from(Constantes.tablaUsuarios)
          .update({
            'nombre': usuario.nombre,
            'apellido': usuario.apellido,
            'telefono': usuario.telefono,
            'rol_id': usuario.rolId,
            'activo': usuario.activo,
            'idioma': usuario.idioma,
          })
          .eq('id', usuario.id);

      // Actualizar en la lista local
      final index = _usuarios.indexWhere((u) => u.id == usuario.id);
      if (index != -1) {
        _usuarios[index] = usuario;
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

  /// Cambiar rol de usuario
  Future<bool> cambiarRol(String usuarioId, String nuevoRolId) async {
    try {
      await _supabase
          .from(Constantes.tablaUsuarios)
          .update({'rol_id': nuevoRolId})
          .eq('id', usuarioId);

      await cargarUsuarios();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Activar/Desactivar usuario
  Future<bool> toggleActivo(String usuarioId, bool activo) async {
    try {
      await _supabase
          .from(Constantes.tablaUsuarios)
          .update({'activo': activo})
          .eq('id', usuarioId);

      final index = _usuarios.indexWhere((u) => u.id == usuarioId);
      if (index != -1) {
        _usuarios[index] = _usuarios[index].copyWith(activo: activo);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Eliminar usuario (soft delete)
  Future<bool> eliminarUsuario(String id) async {
    try {
      await _supabase
          .from(Constantes.tablaUsuarios)
          .update({'activo': false})
          .eq('id', id);

      final index = _usuarios.indexWhere((u) => u.id == id);
      if (index != -1) {
        _usuarios[index] = _usuarios[index].copyWith(activo: false);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Obtener rol por nombre
  Rol? obtenerRolPorNombre(String nombre) {
    try {
      return _roles.firstWhere((r) => r.nombre == nombre);
    } catch (e) {
      return null;
    }
  }

  /// Limpiar error
  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}
