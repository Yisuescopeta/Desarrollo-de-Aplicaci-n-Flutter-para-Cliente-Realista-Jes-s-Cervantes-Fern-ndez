// Modelo de Usuario
// Representa un usuario del sistema CRM

import 'rol.dart';

/// Modelo de datos para un usuario del CRM
class Usuario {
  final String id;
  final String? authId;
  final String email;
  final String nombre;
  final String? apellido;
  final String? telefono;
  final String? fotoUrl;
  final String? rolId;
  final Rol? rol;
  final bool activo;
  final DateTime? ultimoAcceso;
  final String idioma;
  final DateTime createdAt;
  final DateTime updatedAt;

  Usuario({
    required this.id,
    this.authId,
    required this.email,
    required this.nombre,
    this.apellido,
    this.telefono,
    this.fotoUrl,
    this.rolId,
    this.rol,
    this.activo = true,
    this.ultimoAcceso,
    this.idioma = 'es',
    required this.createdAt,
    required this.updatedAt,
  });

  /// Nombre completo del usuario
  String get nombreCompleto => '$nombre ${apellido ?? ''}'.trim();

  /// Iniciales del usuario para avatar
  String get iniciales {
    final partes = nombreCompleto.split(' ');
    if (partes.length >= 2) {
      return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    }
    return nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';
  }

  /// Verifica si el usuario es superadmin
  bool get esSuperAdmin => rol?.nombre == 'superadmin';

  /// Verifica si el usuario es dueño
  bool get esDueno => rol?.nombre == 'dueno';

  /// Verifica si el usuario es empleado
  bool get esEmpleado => rol?.nombre == 'empleado';

  /// Verifica si puede gestionar usuarios
  bool get puedeGestionarUsuarios => 
      rol?.permisos['gestionar_usuarios'] == true;

  /// Verifica si puede exportar datos
  bool get puedeExportar => 
      rol?.permisos['exportar'] == true;

  /// Verifica si puede eliminar registros
  bool get puedeEliminar => 
      rol?.permisos['eliminar'] == true;

  /// Verifica si puede actualizar registros
  bool get puedeActualizar => 
      rol?.permisos['actualizar'] == true;

  /// Crear usuario desde JSON (respuesta de Supabase)
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as String,
      authId: json['auth_id'] as String?,
      email: json['email'] as String,
      nombre: json['nombre'] as String,
      apellido: json['apellido'] as String?,
      telefono: json['telefono'] as String?,
      fotoUrl: json['foto_url'] as String?,
      rolId: json['rol_id'] as String?,
      rol: json['roles'] != null ? Rol.fromJson(json['roles']) : null,
      activo: json['activo'] as bool? ?? true,
      ultimoAcceso: json['ultimo_acceso'] != null
          ? DateTime.parse(json['ultimo_acceso'])
          : null,
      idioma: json['idioma'] as String? ?? 'es',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Convertir usuario a JSON para enviar a Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'auth_id': authId,
      'email': email,
      'nombre': nombre,
      'apellido': apellido,
      'telefono': telefono,
      'foto_url': fotoUrl,
      'rol_id': rolId,
      'activo': activo,
      'ultimo_acceso': ultimoAcceso?.toIso8601String(),
      'idioma': idioma,
    };
  }

  /// Crear copia con campos modificados
  Usuario copyWith({
    String? id,
    String? authId,
    String? email,
    String? nombre,
    String? apellido,
    String? telefono,
    String? fotoUrl,
    String? rolId,
    Rol? rol,
    bool? activo,
    DateTime? ultimoAcceso,
    String? idioma,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Usuario(
      id: id ?? this.id,
      authId: authId ?? this.authId,
      email: email ?? this.email,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      telefono: telefono ?? this.telefono,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      rolId: rolId ?? this.rolId,
      rol: rol ?? this.rol,
      activo: activo ?? this.activo,
      ultimoAcceso: ultimoAcceso ?? this.ultimoAcceso,
      idioma: idioma ?? this.idioma,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'Usuario($nombreCompleto, $email)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Usuario &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
