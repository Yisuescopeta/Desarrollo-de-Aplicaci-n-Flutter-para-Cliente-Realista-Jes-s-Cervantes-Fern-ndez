// Pantalla Detalle Gasto
// Muestra los detalles de un gasto específico

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_gastos.dart';
import '../../modelos/gasto.dart';
import '../../componentes/shimmer_lista.dart';

class PantallaDetalleGasto extends StatefulWidget {
  final String idGasto;

  const PantallaDetalleGasto({super.key, required this.idGasto});

  @override
  State<PantallaDetalleGasto> createState() => _PantallaDetalleGastoState();
}

class _PantallaDetalleGastoState extends State<PantallaDetalleGasto> {
  Gasto? _gasto;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarGasto();
  }

  Future<void> _cargarGasto() async {
    final gasto = await context.read<ServicioGastos>().obtenerGasto(widget.idGasto);
    setState(() {
      _gasto = gasto;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de Gasto')),
        body: const ShimmerLista(),
      );
    }

    if (_gasto == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de Gasto')),
        body: const Center(child: Text('Gasto no encontrado')),
      );
    }

    final formatoFecha = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(_gasto!.numeroGasto ?? 'Gasto'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_rounded), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: TemaApp.colorError),
            onPressed: _eliminarGasto,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: TemaApp.colorError.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: TemaApp.colorError.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_gasto!.categoria != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: TemaApp.colorError.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(_gasto!.categoria!, style: TextStyle(color: TemaApp.colorError, fontWeight: FontWeight.w600)),
                          ),
                        Text(formatoFecha.format(_gasto!.fecha), style: TextStyle(color: TemaApp.colorTextoSecundario)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _gasto!.importeTotalFormateado(),
                      style: TextStyle(color: TemaApp.colorError, fontSize: 36, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_gasto!.descripcion, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: _buildSeccion('Detalles', [
                _buildFila('Importe unitario', _gasto!.importeFormateado()),
                _buildFila('Cantidad', '${_gasto!.cantidad}'),
                _buildFila('Método de pago', _gasto!.nombreMetodoPago),
              ]),
            ),

            if (_gasto!.comentarios != null && _gasto!.comentarios!.isNotEmpty) ...[
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: _buildSeccion('Comentarios', [Text(_gasto!.comentarios!)]),
              ),
            ],

            if (_gasto!.tieneFoto) ...[
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: _buildSeccion('Foto adjunta', [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(_gasto!.fotoUrl!, fit: BoxFit.cover),
                  ),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSeccion(String titulo, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: TemaApp.sombraSuave,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: TextStyle(color: TemaApp.colorTextoSecundario)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _eliminarGasto() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: const Text('¿Estás seguro de eliminar este gasto?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ServicioGastos>().eliminarGasto(widget.idGasto);
              if (mounted) context.pop();
            },
            child: Text('Eliminar', style: TextStyle(color: TemaApp.colorError)),
          ),
        ],
      ),
    );
  }
}
