// Modelo de Rol
// Define los roles y permisos del sistema

/// Modelo de datos para un rol del CRM
class Rol {
  final String id;
  final String nombre;
  final String? descripcion;
  final Map<String, dynamic> permisos;
  final DateTime createdAt;
  final DateTime updatedAt;

  Rol({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.permisos,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Verifica si tiene un permiso específico
  bool tienePermiso(String permiso) {
    return permisos[permiso] == true;
  }

  /// Nombre formateado para mostrar
  String get nombreFormateado {
    switch (nombre) {
      case 'superadmin':
        return 'Super Administrador';
      case 'dueno':
        return 'Dueño';
      case 'empleado':
        return 'Empleado';
      default:
        return nombre;
    }
  }

  /// Crear rol desde JSON
  factory Rol.fromJson(Map<String, dynamic> json) {
    return Rol(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      permisos: json['permisos'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Convertir rol a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'permisos': permisos,
    };
  }

  @override
  String toString() => 'Rol($nombre)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Rol && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
