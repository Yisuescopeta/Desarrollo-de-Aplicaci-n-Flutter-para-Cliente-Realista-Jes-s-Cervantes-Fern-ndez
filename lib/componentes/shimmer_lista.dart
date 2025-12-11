// Componente Shimmer Lista
// Efecto de carga para listas

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../configuracion/tema.dart';

class ShimmerLista extends StatelessWidget {
  final int cantidad;
  final double altura;

  const ShimmerLista({
    super.key,
    this.cantidad = 5,
    this.altura = 100,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[800]!
        : Colors.grey[300]!;
    final highlightColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[700]!
        : Colors.grey[100]!;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cantidad,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Container(
            height: altura,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }
}

class ShimmerBox extends StatelessWidget {
  final double ancho;
  final double alto;
  final double radio;

  const ShimmerBox({
    super.key,
    this.ancho = double.infinity,
    this.alto = 100,
    this.radio = 12,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[800]!
        : Colors.grey[300]!;
    final highlightColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[700]!
        : Colors.grey[100]!;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: ancho,
        height: alto,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radio),
        ),
      ),
    );
  }
}
