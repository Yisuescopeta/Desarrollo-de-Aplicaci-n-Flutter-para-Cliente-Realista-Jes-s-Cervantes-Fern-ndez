// Modelo de Categoría
// Representa una categoría de productos

import 'package:flutter/material.dart';

/// Modelo de datos para una categoría de productos
class Categoria {
  final String id;
  final String nombre;
  final String? descripcion;
  final String color;
  final String icono;
  final bool activa;
  final DateTime createdAt;
  final DateTime updatedAt;

  Categoria({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.color = '#6366F1',
    this.icono = 'category',
    this.activa = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Obtener color como Color de Flutter
  Color get colorFlutter {
    try {
      return Color(int.parse(color.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFF6366F1);
    }
  }

  /// Crear categoría desde JSON
  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      color: json['color'] as String? ?? '#6366F1',
      icono: json['icono'] as String? ?? 'category',
      activa: json['activa'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Convertir categoría a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'color': color,
      'icono': icono,
      'activa': activa,
    };
  }

  /// Crear copia con campos modificados
  Categoria copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? color,
    String? icono,
    bool? activa,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Categoria(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      color: color ?? this.color,
      icono: icono ?? this.icono,
      activa: activa ?? this.activa,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'Categoria($nombre)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Categoria && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
