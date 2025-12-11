// Modelo de Método de Pago
// Representa un método de pago disponible

import 'package:flutter/material.dart';

/// Modelo de datos para un método de pago
class MetodoPago {
  final String id;
  final String nombre;
  final String icono;
  final bool activo;
  final DateTime createdAt;

  MetodoPago({
    required this.id,
    required this.nombre,
    this.icono = 'payment',
    this.activo = true,
    required this.createdAt,
  });

  /// Obtener icono de Flutter
  IconData get iconoFlutter {
    switch (icono) {
      case 'money':
        return Icons.attach_money;
      case 'credit_card':
        return Icons.credit_card;
      case 'account_balance':
        return Icons.account_balance;
      case 'paypal':
        return Icons.payment;
      default:
        return Icons.more_horiz;
    }
  }

  /// Crear método de pago desde JSON
  factory MetodoPago.fromJson(Map<String, dynamic> json) {
    return MetodoPago(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      icono: json['icono'] as String? ?? 'payment',
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  /// Convertir método de pago a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'icono': icono,
      'activo': activo,
    };
  }

  @override
  String toString() => 'MetodoPago($nombre)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MetodoPago && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
