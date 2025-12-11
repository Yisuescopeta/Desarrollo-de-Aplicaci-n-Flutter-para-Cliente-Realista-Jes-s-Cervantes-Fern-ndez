// Modelo de Alerta
// Representa una alerta o notificación del sistema

/// Tipos de alerta disponibles
enum TipoAlerta {
  stockBajo,
  ventaRealizada,
  nuevoUsuario,
  sistemaGeneral,
}

/// Modelo de datos para una alerta
class Alerta {
  final String id;
  final String tipo;
  final String titulo;
  final String? mensaje;
  final bool leida;
  final String? usuarioId;
  final String? referenciaTipo;
  final String? referenciaId;
  final DateTime createdAt;

  Alerta({
    required this.id,
    required this.tipo,
    required this.titulo,
    this.mensaje,
    this.leida = false,
    this.usuarioId,
    this.referenciaTipo,
    this.referenciaId,
    required this.createdAt,
  });

  /// Tipo de alerta como enum
  TipoAlerta get tipoEnum {
    switch (tipo) {
      case 'stock_bajo':
        return TipoAlerta.stockBajo;
      case 'venta_realizada':
        return TipoAlerta.ventaRealizada;
      case 'nuevo_usuario':
        return TipoAlerta.nuevoUsuario;
      default:
        return TipoAlerta.sistemaGeneral;
    }
  }

  /// Icono según el tipo de alerta
  String get icono {
    switch (tipo) {
      case 'stock_bajo':
        return 'inventory';
      case 'venta_realizada':
        return 'shopping_cart';
      case 'nuevo_usuario':
        return 'person_add';
      default:
        return 'notifications';
    }
  }

  /// Color según el tipo de alerta
  int get colorHex {
    switch (tipo) {
      case 'stock_bajo':
        return 0xFFF59E0B; // Amarillo
      case 'venta_realizada':
        return 0xFF10B981; // Verde
      case 'nuevo_usuario':
        return 0xFF3B82F6; // Azul
      default:
        return 0xFF6366F1; // Morado
    }
  }

  /// Crear alerta desde JSON
  factory Alerta.fromJson(Map<String, dynamic> json) {
    return Alerta(
      id: json['id'] as String,
      tipo: json['tipo'] as String,
      titulo: json['titulo'] as String,
      mensaje: json['mensaje'] as String?,
      leida: json['leida'] as bool? ?? false,
      usuarioId: json['usuario_id'] as String?,
      referenciaTipo: json['referencia_tipo'] as String?,
      referenciaId: json['referencia_id'] as String?,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  /// Convertir alerta a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tipo': tipo,
      'titulo': titulo,
      'mensaje': mensaje,
      'leida': leida,
      'usuario_id': usuarioId,
      'referencia_tipo': referenciaTipo,
      'referencia_id': referenciaId,
    };
  }

  /// Crear copia con campos modificados
  Alerta copyWith({
    String? id,
    String? tipo,
    String? titulo,
    String? mensaje,
    bool? leida,
    String? usuarioId,
    String? referenciaTipo,
    String? referenciaId,
    DateTime? createdAt,
  }) {
    return Alerta(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      titulo: titulo ?? this.titulo,
      mensaje: mensaje ?? this.mensaje,
      leida: leida ?? this.leida,
      usuarioId: usuarioId ?? this.usuarioId,
      referenciaTipo: referenciaTipo ?? this.referenciaTipo,
      referenciaId: referenciaId ?? this.referenciaId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Alerta($titulo)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Alerta && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
