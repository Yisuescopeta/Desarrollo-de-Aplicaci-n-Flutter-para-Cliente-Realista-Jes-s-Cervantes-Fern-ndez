// Modelo de Producto
// Representa un producto del catálogo

import 'categoria.dart';

/// Modelo de datos para un producto del catálogo
class Producto {
  final String id;
  final String nombre;
  final String? descripcion;
  final double precio;
  final double costo;
  final int stock;
  final int stockMinimo;
  final String? codigoBarras;
  final String? categoriaId;
  final Categoria? categoria;
  final String? imagenUrl;
  final bool activo;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Producto({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.precio,
    this.costo = 0,
    this.stock = 0,
    this.stockMinimo = 5,
    this.codigoBarras,
    this.categoriaId,
    this.categoria,
    this.imagenUrl,
    this.activo = true,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Margen de ganancia
  double get margen => precio - costo;

  /// Porcentaje de margen
  double get porcentajeMargen => costo > 0 ? ((precio - costo) / costo) * 100 : 0;

  /// Valor total del inventario
  double get valorInventario => precio * stock;

  /// Verifica si el stock está bajo
  bool get stockBajo => stock <= stockMinimo;

  /// Verifica si no hay stock
  bool get sinStock => stock <= 0;

  /// Nombre de la categoría
  String get nombreCategoria => categoria?.nombre ?? 'Sin categoría';

  /// Precio formateado
  String precioFormateado([String simbolo = '€']) => 
      '$simbolo ${precio.toStringAsFixed(2)}';

  /// Crear producto desde JSON
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      precio: (json['precio'] as num).toDouble(),
      costo: (json['costo'] as num?)?.toDouble() ?? 0,
      stock: json['stock'] as int? ?? 0,
      stockMinimo: json['stock_minimo'] as int? ?? 5,
      codigoBarras: json['codigo_barras'] as String?,
      categoriaId: json['categoria_id'] as String?,
      categoria: json['categorias'] != null
          ? Categoria.fromJson(json['categorias'])
          : null,
      imagenUrl: json['imagen_url'] as String?,
      activo: json['activo'] as bool? ?? true,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Convertir producto a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'costo': costo,
      'stock': stock,
      'stock_minimo': stockMinimo,
      'codigo_barras': codigoBarras,
      'categoria_id': categoriaId,
      'imagen_url': imagenUrl,
      'activo': activo,
      'created_by': createdBy,
    };
  }

  /// Crear copia con campos modificados
  Producto copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    double? precio,
    double? costo,
    int? stock,
    int? stockMinimo,
    String? codigoBarras,
    String? categoriaId,
    Categoria? categoria,
    String? imagenUrl,
    bool? activo,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      costo: costo ?? this.costo,
      stock: stock ?? this.stock,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      codigoBarras: codigoBarras ?? this.codigoBarras,
      categoriaId: categoriaId ?? this.categoriaId,
      categoria: categoria ?? this.categoria,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      activo: activo ?? this.activo,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'Producto($nombre, $precioFormateado())';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Producto && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
