// Modelo de Detalle de Venta
// Representa un item dentro de una venta

import 'producto.dart';

/// Modelo de datos para el detalle de una venta
class DetalleVenta {
  final String id;
  final String ventaId;
  final String productoId;
  final Producto? producto;
  final int cantidad;
  final double precioUnitario;
  final double descuento;
  final double subtotal;
  final DateTime createdAt;

  DetalleVenta({
    required this.id,
    required this.ventaId,
    required this.productoId,
    this.producto,
    required this.cantidad,
    required this.precioUnitario,
    this.descuento = 0,
    required this.subtotal,
    required this.createdAt,
  });

  /// Nombre del producto
  String get nombreProducto => producto?.nombre ?? 'Producto eliminado';

  /// Precio unitario formateado
  String precioFormateado([String simbolo = '€']) => 
      '$simbolo ${precioUnitario.toStringAsFixed(2)}';

  /// Subtotal formateado
  String subtotalFormateado([String simbolo = '€']) => 
      '$simbolo ${subtotal.toStringAsFixed(2)}';

  /// Crear detalle desde JSON
  factory DetalleVenta.fromJson(Map<String, dynamic> json) {
    return DetalleVenta(
      id: json['id'] as String,
      ventaId: json['venta_id'] as String,
      productoId: json['producto_id'] as String,
      producto: json['productos'] != null
          ? Producto.fromJson(json['productos'])
          : null,
      cantidad: json['cantidad'] as int,
      precioUnitario: (json['precio_unitario'] as num).toDouble(),
      descuento: (json['descuento'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  /// Convertir detalle a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'venta_id': ventaId,
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'descuento': descuento,
      'subtotal': subtotal,
    };
  }

  /// Crear copia con campos modificados
  DetalleVenta copyWith({
    String? id,
    String? ventaId,
    String? productoId,
    Producto? producto,
    int? cantidad,
    double? precioUnitario,
    double? descuento,
    double? subtotal,
    DateTime? createdAt,
  }) {
    return DetalleVenta(
      id: id ?? this.id,
      ventaId: ventaId ?? this.ventaId,
      productoId: productoId ?? this.productoId,
      producto: producto ?? this.producto,
      cantidad: cantidad ?? this.cantidad,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      descuento: descuento ?? this.descuento,
      subtotal: subtotal ?? this.subtotal,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'DetalleVenta($nombreProducto x$cantidad)';
}
