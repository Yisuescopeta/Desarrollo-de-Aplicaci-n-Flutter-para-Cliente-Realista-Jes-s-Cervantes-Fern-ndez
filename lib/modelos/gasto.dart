// Modelo de Gasto
// Representa un gasto realizado

import 'metodo_pago.dart';
import 'usuario.dart';

/// Modelo de datos para un gasto
class Gasto {
  final String id;
  final String? numeroGasto;
  final DateTime fecha;
  final double importe;
  final String descripcion;
  final int cantidad;
  final String? metodoPagoId;
  final MetodoPago? metodoPago;
  final String? categoria;
  final String? comentarios;
  final String? fotoUrl;
  final String? usuarioId;
  final Usuario? usuario;
  final DateTime createdAt;
  final DateTime updatedAt;

  Gasto({
    required this.id,
    this.numeroGasto,
    required this.fecha,
    required this.importe,
    required this.descripcion,
    this.cantidad = 1,
    this.metodoPagoId,
    this.metodoPago,
    this.categoria,
    this.comentarios,
    this.fotoUrl,
    this.usuarioId,
    this.usuario,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Importe total
  double get importeTotal => importe * cantidad;

  /// Nombre del método de pago
  String get nombreMetodoPago => metodoPago?.nombre ?? 'No especificado';

  /// Tiene foto adjunta
  bool get tieneFoto => fotoUrl != null && fotoUrl!.isNotEmpty;

  /// Importe formateado
  String importeFormateado([String simbolo = '€']) => 
      '$simbolo ${importe.toStringAsFixed(2)}';

  /// Importe total formateado
  String importeTotalFormateado([String simbolo = '€']) => 
      '$simbolo ${importeTotal.toStringAsFixed(2)}';

  /// Crear gasto desde JSON
  factory Gasto.fromJson(Map<String, dynamic> json) {
    return Gasto(
      id: json['id'] as String,
      numeroGasto: json['numero_gasto'] as String?,
      fecha: DateTime.parse(json['fecha']),
      importe: (json['importe'] as num).toDouble(),
      descripcion: json['descripcion'] as String,
      cantidad: json['cantidad'] as int? ?? 1,
      metodoPagoId: json['metodo_pago_id'] as String?,
      metodoPago: json['metodos_pago'] != null
          ? MetodoPago.fromJson(json['metodos_pago'])
          : null,
      categoria: json['categoria'] as String?,
      comentarios: json['comentarios'] as String?,
      fotoUrl: json['foto_url'] as String?,
      usuarioId: json['usuario_id'] as String?,
      usuario: json['usuarios'] != null
          ? Usuario.fromJson(json['usuarios'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Convertir gasto a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numero_gasto': numeroGasto,
      'fecha': fecha.toIso8601String(),
      'importe': importe,
      'descripcion': descripcion,
      'cantidad': cantidad,
      'metodo_pago_id': metodoPagoId,
      'categoria': categoria,
      'comentarios': comentarios,
      'foto_url': fotoUrl,
      'usuario_id': usuarioId,
    };
  }

  /// Crear copia con campos modificados
  Gasto copyWith({
    String? id,
    String? numeroGasto,
    DateTime? fecha,
    double? importe,
    String? descripcion,
    int? cantidad,
    String? metodoPagoId,
    MetodoPago? metodoPago,
    String? categoria,
    String? comentarios,
    String? fotoUrl,
    String? usuarioId,
    Usuario? usuario,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Gasto(
      id: id ?? this.id,
      numeroGasto: numeroGasto ?? this.numeroGasto,
      fecha: fecha ?? this.fecha,
      importe: importe ?? this.importe,
      descripcion: descripcion ?? this.descripcion,
      cantidad: cantidad ?? this.cantidad,
      metodoPagoId: metodoPagoId ?? this.metodoPagoId,
      metodoPago: metodoPago ?? this.metodoPago,
      categoria: categoria ?? this.categoria,
      comentarios: comentarios ?? this.comentarios,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      usuarioId: usuarioId ?? this.usuarioId,
      usuario: usuario ?? this.usuario,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'Gasto($descripcion, $importeFormateado())';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Gasto && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
