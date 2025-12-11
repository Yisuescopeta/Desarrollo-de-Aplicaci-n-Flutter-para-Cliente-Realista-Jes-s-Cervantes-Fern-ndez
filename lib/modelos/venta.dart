// Modelo de Venta
// Representa una venta realizada

import 'detalle_venta.dart';
import 'metodo_pago.dart';
import 'usuario.dart';

/// Estados posibles de una venta
enum EstadoVenta {
  pendiente,
  completada,
  cancelada,
  devuelta,
}

/// Modelo de datos para una venta
class Venta {
  final String id;
  final String? numeroVenta;
  final DateTime fecha;
  final double subtotal;
  final double impuestos;
  final double descuento;
  final double total;
  final String? metodoPagoId;
  final MetodoPago? metodoPago;
  final String? comentarios;
  final String estado;
  final String? usuarioId;
  final Usuario? usuario;
  final List<DetalleVenta> detalles;
  final DateTime createdAt;
  final DateTime updatedAt;

  Venta({
    required this.id,
    this.numeroVenta,
    required this.fecha,
    this.subtotal = 0,
    this.impuestos = 0,
    this.descuento = 0,
    required this.total,
    this.metodoPagoId,
    this.metodoPago,
    this.comentarios,
    this.estado = 'completada',
    this.usuarioId,
    this.usuario,
    this.detalles = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Cantidad total de productos
  int get cantidadTotal => 
      detalles.fold(0, (sum, d) => sum + d.cantidad);

  /// Nombre del método de pago
  String get nombreMetodoPago => metodoPago?.nombre ?? 'No especificado';

  /// Estado formateado
  String get estadoFormateado {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'completada':
        return 'Completada';
      case 'cancelada':
        return 'Cancelada';
      case 'devuelta':
        return 'Devuelta';
      default:
        return estado;
    }
  }

  /// Total formateado
  String totalFormateado([String simbolo = '€']) => 
      '$simbolo ${total.toStringAsFixed(2)}';

  /// Crear venta desde JSON
  factory Venta.fromJson(Map<String, dynamic> json) {
    return Venta(
      id: json['id'] as String,
      numeroVenta: json['numero_venta'] as String?,
      fecha: DateTime.parse(json['fecha']),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      impuestos: (json['impuestos'] as num?)?.toDouble() ?? 0,
      descuento: (json['descuento'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num).toDouble(),
      metodoPagoId: json['metodo_pago_id'] as String?,
      metodoPago: json['metodos_pago'] != null
          ? MetodoPago.fromJson(json['metodos_pago'])
          : null,
      comentarios: json['comentarios'] as String?,
      estado: json['estado'] as String? ?? 'completada',
      usuarioId: json['usuario_id'] as String?,
      usuario: json['usuarios'] != null
          ? Usuario.fromJson(json['usuarios'])
          : null,
      detalles: json['detalle_ventas'] != null
          ? (json['detalle_ventas'] as List)
              .map((d) => DetalleVenta.fromJson(d))
              .toList()
          : [],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Convertir venta a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numero_venta': numeroVenta,
      'fecha': fecha.toIso8601String(),
      'subtotal': subtotal,
      'impuestos': impuestos,
      'descuento': descuento,
      'total': total,
      'metodo_pago_id': metodoPagoId,
      'comentarios': comentarios,
      'estado': estado,
      'usuario_id': usuarioId,
    };
  }

  /// Crear copia con campos modificados
  Venta copyWith({
    String? id,
    String? numeroVenta,
    DateTime? fecha,
    double? subtotal,
    double? impuestos,
    double? descuento,
    double? total,
    String? metodoPagoId,
    MetodoPago? metodoPago,
    String? comentarios,
    String? estado,
    String? usuarioId,
    Usuario? usuario,
    List<DetalleVenta>? detalles,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Venta(
      id: id ?? this.id,
      numeroVenta: numeroVenta ?? this.numeroVenta,
      fecha: fecha ?? this.fecha,
      subtotal: subtotal ?? this.subtotal,
      impuestos: impuestos ?? this.impuestos,
      descuento: descuento ?? this.descuento,
      total: total ?? this.total,
      metodoPagoId: metodoPagoId ?? this.metodoPagoId,
      metodoPago: metodoPago ?? this.metodoPago,
      comentarios: comentarios ?? this.comentarios,
      estado: estado ?? this.estado,
      usuarioId: usuarioId ?? this.usuarioId,
      usuario: usuario ?? this.usuario,
      detalles: detalles ?? this.detalles,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'Venta($numeroVenta, $totalFormateado())';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Venta && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
