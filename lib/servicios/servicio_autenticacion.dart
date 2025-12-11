// Servicio de Autenticación
// Maneja login, registro y sesión de usuarios

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modelos/usuario.dart';
import '../configuracion/constantes.dart';

/// Estados de autenticación
enum EstadoAuth {
  inicial,
  cargando,
  autenticado,
  noAutenticado,
  error,
}

/// Servicio de autenticación con Supabase
class ServicioAutenticacion extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  EstadoAuth _estado = EstadoAuth.inicial;
  Usuario? _usuarioActual;
  String? _mensajeError;

  // Getters
  EstadoAuth get estado => _estado;
  Usuario? get usuarioActual => _usuarioActual;
  String? get mensajeError => _mensajeError;
  bool get estaAutenticado => _estado == EstadoAuth.autenticado;
  Session? get sesionActual => _supabase.auth.currentSession;
  User? get authUser => _supabase.auth.currentUser;

  ServicioAutenticacion() {
    _inicializarListener();
  }

  /// Inicializar listener de cambios de autenticación
  void _inicializarListener() {
    _supabase.auth.onAuthStateChange.listen((data) async {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        await _cargarUsuarioActual();
      } else if (event == AuthChangeEvent.signedOut) {
        _usuarioActual = null;
        _estado = EstadoAuth.noAutenticado;
        notifyListeners();
      }
    });
  }

  /// Verificar sesión existente
  Future<bool> verificarSesion() async {
    try {
      _estado = EstadoAuth.cargando;
      notifyListeners();

      final session = _supabase.auth.currentSession;
      if (session != null) {
        await _cargarUsuarioActual();
        return true;
      }
      
      _estado = EstadoAuth.noAutenticado;
      notifyListeners();
      return false;
    } catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Cargar datos del usuario actual desde la base de datos
  Future<void> _cargarUsuarioActual() async {
    try {
      final authUser = _supabase.auth.currentUser;
      if (authUser == null) {
        debugPrint('No hay usuario autenticado en Supabase Auth');
        _estado = EstadoAuth.noAutenticado;
        notifyListeners();
        return;
      }

      debugPrint('Buscando usuario con auth_id: ${authUser.id}');

      // Primero intentar buscar por auth_id
      var response = await _supabase
          .from(Constantes.tablaUsuarios)
          .select('*, roles(*)')
          .eq('auth_id', authUser.id)
          .maybeSingle();

      // Si no se encuentra por auth_id, buscar por email y actualizar auth_id
      if (response == null && authUser.email != null) {
        debugPrint('No encontrado por auth_id, buscando por email: ${authUser.email}');
        
        response = await _supabase
            .from(Constantes.tablaUsuarios)
            .select('*, roles(*)')
            .eq('email', authUser.email!)
            .maybeSingle();

        // Si encontramos por email, actualizar el auth_id
        if (response != null) {
          debugPrint('Usuario encontrado por email, actualizando auth_id');
          await _supabase
              .from(Constantes.tablaUsuarios)
              .update({'auth_id': authUser.id})
              .eq('id', response['id']);
          
          // Recargar con el auth_id actualizado
          response = await _supabase
              .from(Constantes.tablaUsuarios)
              .select('*, roles(*)')
              .eq('id', response['id'])
              .single();
        }
      }

      // Si aún no existe, crear el usuario automáticamente
      if (response == null) {
        debugPrint('Usuario no existe en la tabla, creando nuevo registro');
        await _crearUsuarioDesdeAuth(authUser);
        return;
      }

      _usuarioActual = Usuario.fromJson(response);
      debugPrint('Usuario cargado: ${_usuarioActual?.nombreCompleto}');
      
      // Actualizar último acceso
      await _supabase
          .from(Constantes.tablaUsuarios)
          .update({'ultimo_acceso': DateTime.now().toIso8601String()})
          .eq('id', _usuarioActual!.id);

      _estado = EstadoAuth.autenticado;
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando usuario: $e');
      _estado = EstadoAuth.error;
      _mensajeError = 'Error al cargar datos del usuario';
      notifyListeners();
    }
  }

  /// Crear usuario en la tabla desde los datos de Supabase Auth
  Future<void> _crearUsuarioDesdeAuth(User authUser) async {
    try {
      // Obtener rol de empleado por defecto
      final rolResponse = await _supabase
          .from(Constantes.tablaRoles)
          .select('id')
          .eq('nombre', Constantes.rolEmpleado)
          .maybeSingle();

      final String? rolId = rolResponse?['id'];

      // Extraer nombre del email o metadata
      String nombre = 'Usuario';
      String? apellido;
      
      if (authUser.userMetadata != null) {
        nombre = authUser.userMetadata!['full_name'] ?? 
                 authUser.userMetadata!['name'] ?? 
                 authUser.email?.split('@').first ?? 
                 'Usuario';
      } else if (authUser.email != null) {
        nombre = authUser.email!.split('@').first;
      }

      // Crear el registro del usuario
      final nuevoUsuario = await _supabase
          .from(Constantes.tablaUsuarios)
          .insert({
            'auth_id': authUser.id,
            'email': authUser.email,
            'nombre': nombre,
            'apellido': apellido,
            'rol_id': rolId,
            'activo': true,
            'ultimo_acceso': DateTime.now().toIso8601String(),
          })
          .select('*, roles(*)')
          .single();

      _usuarioActual = Usuario.fromJson(nuevoUsuario);
      debugPrint('Nuevo usuario creado: ${_usuarioActual?.nombreCompleto}');
      
      _estado = EstadoAuth.autenticado;
      notifyListeners();
    } catch (e) {
      debugPrint('Error creando usuario desde auth: $e');
      _estado = EstadoAuth.error;
      _mensajeError = 'Error al crear perfil de usuario';
      notifyListeners();
    }
  }

  /// Iniciar sesión con email y contraseña
  Future<bool> iniciarSesionEmail({
    required String email,
    required String password,
  }) async {
    try {
      _estado = EstadoAuth.cargando;
      _mensajeError = null;
      notifyListeners();

      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _cargarUsuarioActual();
        return true;
      }

      _estado = EstadoAuth.error;
      _mensajeError = 'Error al iniciar sesión';
      notifyListeners();
      return false;
    } on AuthException catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = _traducirErrorAuth(e.message);
      notifyListeners();
      return false;
    } catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Registrar nuevo usuario
  Future<bool> registrarUsuario({
    required String email,
    required String password,
    required String nombre,
    String? apellido,
    String? telefono,
  }) async {
    try {
      _estado = EstadoAuth.cargando;
      _mensajeError = null;
      notifyListeners();

      // Registrar en Supabase Auth
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        _estado = EstadoAuth.error;
        _mensajeError = 'Error al crear la cuenta';
        notifyListeners();
        return false;
      }

      // Obtener rol de empleado por defecto
      final rolResponse = await _supabase
          .from(Constantes.tablaRoles)
          .select('id')
          .eq('nombre', Constantes.rolEmpleado)
          .single();

      // Crear registro en tabla usuarios con auth_id
      await _supabase.from(Constantes.tablaUsuarios).insert({
        'auth_id': authResponse.user!.id,
        'email': email,
        'nombre': nombre,
        'apellido': apellido,
        'telefono': telefono,
        'rol_id': rolResponse['id'],
        'activo': true,
      });

      await _cargarUsuarioActual();
      return true;
    } on AuthException catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = _traducirErrorAuth(e.message);
      notifyListeners();
      return false;
    } catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Iniciar sesión con Google
  Future<bool> iniciarSesionGoogle() async {
    try {
      _estado = EstadoAuth.cargando;
      _mensajeError = null;
      notifyListeners();

      final response = await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : 'io.supabase.crm://login-callback/',
      );

      if (!response) {
        _estado = EstadoAuth.error;
        _mensajeError = 'Error al iniciar sesión con Google';
        notifyListeners();
        return false;
      }

      return true;
    } catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Enviar código OTP al teléfono
  Future<bool> enviarCodigoTelefono(String telefono) async {
    try {
      _estado = EstadoAuth.cargando;
      _mensajeError = null;
      notifyListeners();

      // Formatear teléfono con código de país si no lo tiene
      String telefonoFormateado = telefono;
      if (!telefono.startsWith('+')) {
        telefonoFormateado = '+34$telefono'; // España por defecto
      }

      await _supabase.auth.signInWithOtp(
        phone: telefonoFormateado,
      );

      _estado = EstadoAuth.noAutenticado;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = _traducirErrorAuth(e.message);
      notifyListeners();
      return false;
    } catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = 'Error al enviar código: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Verificar código OTP del teléfono
  Future<bool> verificarCodigoTelefono({
    required String telefono,
    required String codigo,
  }) async {
    try {
      _estado = EstadoAuth.cargando;
      _mensajeError = null;
      notifyListeners();

      // Formatear teléfono con código de país si no lo tiene
      String telefonoFormateado = telefono;
      if (!telefono.startsWith('+')) {
        telefonoFormateado = '+34$telefono';
      }

      final response = await _supabase.auth.verifyOTP(
        phone: telefonoFormateado,
        token: codigo,
        type: OtpType.sms,
      );

      if (response.user != null) {
        await _cargarUsuarioActual();
        return true;
      }

      _estado = EstadoAuth.error;
      _mensajeError = 'Código inválido';
      notifyListeners();
      return false;
    } on AuthException catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = _traducirErrorAuth(e.message);
      notifyListeners();
      return false;
    } catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Recuperar contraseña
  Future<bool> recuperarPassword(String email) async {
    try {
      _estado = EstadoAuth.cargando;
      _mensajeError = null;
      notifyListeners();

      await _supabase.auth.resetPasswordForEmail(email);

      _estado = EstadoAuth.noAutenticado;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = _traducirErrorAuth(e.message);
      notifyListeners();
      return false;
    } catch (e) {
      _estado = EstadoAuth.error;
      _mensajeError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Cerrar sesión
  Future<void> cerrarSesion() async {
    try {
      await _supabase.auth.signOut();
      _usuarioActual = null;
      _estado = EstadoAuth.noAutenticado;
      notifyListeners();
    } catch (e) {
      debugPrint('Error cerrando sesión: $e');
    }
  }

  /// Actualizar perfil del usuario
  Future<bool> actualizarPerfil({
    String? nombre,
    String? apellido,
    String? telefono,
    String? fotoUrl,
  }) async {
    try {
      if (_usuarioActual == null) return false;

      final updates = <String, dynamic>{};
      if (nombre != null) updates['nombre'] = nombre;
      if (apellido != null) updates['apellido'] = apellido;
      if (telefono != null) updates['telefono'] = telefono;
      if (fotoUrl != null) updates['foto_url'] = fotoUrl;

      await _supabase
          .from(Constantes.tablaUsuarios)
          .update(updates)
          .eq('id', _usuarioActual!.id);

      await _cargarUsuarioActual();
      return true;
    } catch (e) {
      _mensajeError = e.toString();
      return false;
    }
  }

  /// Cambiar contraseña
  Future<bool> cambiarPassword(String nuevaPassword) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: nuevaPassword),
      );
      return true;
    } catch (e) {
      _mensajeError = e.toString();
      return false;
    }
  }

  /// Traducir mensajes de error de autenticación
  String _traducirErrorAuth(String mensaje) {
    if (mensaje.contains('Invalid login credentials')) {
      return 'Email o contraseña incorrectos';
    }
    if (mensaje.contains('Email not confirmed')) {
      return 'Por favor confirma tu email';
    }
    if (mensaje.contains('User already registered')) {
      return 'Este email ya está registrado';
    }
    if (mensaje.contains('Password should be')) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    if (mensaje.contains('Invalid email')) {
      return 'Email inválido';
    }
    return mensaje;
  }

  /// Limpiar error
  void limpiarError() {
    _mensajeError = null;
    notifyListeners();
  }
}
