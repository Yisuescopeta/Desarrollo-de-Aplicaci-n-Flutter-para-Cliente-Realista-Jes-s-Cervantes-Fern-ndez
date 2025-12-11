// Componente Filtro Fecha
// Bottom sheet para filtrar por rango de fechas

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../configuracion/tema.dart';
import 'boton_primario.dart';

class FiltroFecha extends StatefulWidget {
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final void Function(DateTime? inicio, DateTime? fin) onAplicar;

  const FiltroFecha({
    super.key,
    this.fechaInicio,
    this.fechaFin,
    required this.onAplicar,
  });

  @override
  State<FiltroFecha> createState() => _FiltroFechaState();
}

class _FiltroFechaState extends State<FiltroFecha> {
  late DateTime? _fechaInicio;
  late DateTime? _fechaFin;
  String _filtroRapido = 'personalizado';

  @override
  void initState() {
    super.initState();
    _fechaInicio = widget.fechaInicio;
    _fechaFin = widget.fechaFin;
  }

  void _aplicarFiltroRapido(String filtro) {
    setState(() {
      _filtroRapido = filtro;
      final ahora = DateTime.now();
      
      switch (filtro) {
        case 'hoy':
          _fechaInicio = DateTime(ahora.year, ahora.month, ahora.day);
          _fechaFin = ahora;
          break;
        case 'semana':
          _fechaInicio = ahora.subtract(const Duration(days: 7));
          _fechaFin = ahora;
          break;
        case 'mes':
          _fechaInicio = DateTime(ahora.year, ahora.month, 1);
          _fechaFin = ahora;
          break;
        case 'trimestre':
          _fechaInicio = ahora.subtract(const Duration(days: 90));
          _fechaFin = ahora;
          break;
        case 'todo':
          _fechaInicio = null;
          _fechaFin = null;
          break;
      }
    });
  }

  Future<void> _seleccionarFecha(bool esInicio) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: esInicio ? (_fechaInicio ?? DateTime.now()) : (_fechaFin ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (fecha != null) {
      setState(() {
        _filtroRapido = 'personalizado';
        if (esInicio) {
          _fechaInicio = fecha;
        } else {
          _fechaFin = fecha;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatoFecha = DateFormat('dd/MM/yyyy');

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: TemaApp.colorBorde,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          Text(
            'Filtrar por fecha',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          
          const SizedBox(height: 20),
          
          // Filtros rápidos
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildChipFiltro('hoy', 'Hoy'),
              _buildChipFiltro('semana', 'Última semana'),
              _buildChipFiltro('mes', 'Este mes'),
              _buildChipFiltro('trimestre', 'Último trimestre'),
              _buildChipFiltro('todo', 'Todo'),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Rango personalizado
          Text(
            'Rango personalizado',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: TemaApp.colorTextoSecundario),
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _seleccionarFecha(true),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: TemaApp.colorBorde),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 18),
                        const SizedBox(width: 8),
                        Text(_fechaInicio != null ? formatoFecha.format(_fechaInicio!) : 'Inicio'),
                      ],
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(Icons.arrow_forward, size: 18),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => _seleccionarFecha(false),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: TemaApp.colorBorde),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 18),
                        const SizedBox(width: 8),
                        Text(_fechaFin != null ? formatoFecha.format(_fechaFin!) : 'Fin'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Botones
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _fechaInicio = null;
                      _fechaFin = null;
                      _filtroRapido = 'todo';
                    });
                  },
                  child: const Text('Limpiar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: BotonPrimario(
                  texto: 'Aplicar',
                  onPressed: () => widget.onAplicar(_fechaInicio, _fechaFin),
                ),
              ),
            ],
          ),
          
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildChipFiltro(String valor, String texto) {
    final seleccionado = _filtroRapido == valor;
    
    return FilterChip(
      label: Text(texto),
      selected: seleccionado,
      onSelected: (_) => _aplicarFiltroRapido(valor),
      selectedColor: TemaApp.colorPrimario.withOpacity(0.2),
      checkmarkColor: TemaApp.colorPrimario,
    );
  }
}
