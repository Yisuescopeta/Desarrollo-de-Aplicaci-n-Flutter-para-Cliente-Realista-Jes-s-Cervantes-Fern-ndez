// Pantalla de Alertas
// Lista de alertas y notificaciones

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_alertas.dart';
import '../../modelos/alerta.dart';

class PantallaAlertas extends StatefulWidget {
  const PantallaAlertas({super.key});

  @override
  State<PantallaAlertas> createState() => _PantallaAlertasState();
}

class _PantallaAlertasState extends State<PantallaAlertas> {
  @override
  void initState() {
    super.initState();
    context.read<ServicioAlertas>().cargarAlertas();
  }

  @override
  Widget build(BuildContext context) {
    final alertasService = context.watch<ServicioAlertas>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
        actions: [
          if (alertasService.cantidadNoLeidas > 0)
            TextButton(
              onPressed: () => alertasService.marcarTodasComoLeidas(),
              child: const Text('Marcar todas leídas'),
            ),
        ],
      ),
      body: alertasService.alertas.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 80, color: TemaApp.colorTextoSecundario.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  Text('No hay alertas', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: TemaApp.colorTextoSecundario)),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () => alertasService.cargarAlertas(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: alertasService.alertas.length,
                itemBuilder: (context, index) {
                  return FadeInUp(
                    delay: Duration(milliseconds: index * 50),
                    child: _buildTarjetaAlerta(alertasService.alertas[index]),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildTarjetaAlerta(Alerta alerta) {
    final color = Color(alerta.colorHex);
    
    return Dismissible(
      key: Key(alerta.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: TemaApp.colorError,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => context.read<ServicioAlertas>().eliminarAlerta(alerta.id),
      child: GestureDetector(
        onTap: () {
          if (!alerta.leida) {
            context.read<ServicioAlertas>().marcarComoLeida(alerta.id);
          }
          // Navegar a la referencia si existe
          if (alerta.referenciaTipo == 'producto' && alerta.referenciaId != null) {
            context.push('/productos/${alerta.referenciaId}');
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: alerta.leida
                ? Theme.of(context).colorScheme.surface
                : color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: alerta.leida
                ? null
                : Border.all(color: color.withOpacity(0.3)),
            boxShadow: TemaApp.sombraSuave,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_obtenerIcono(alerta.tipo), color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            alerta.titulo,
                            style: TextStyle(
                              fontWeight: alerta.leida ? FontWeight.w500 : FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!alerta.leida)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    if (alerta.mensaje != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        alerta.mensaje!,
                        style: TextStyle(
                          color: TemaApp.colorTextoSecundario,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      _formatearFecha(alerta.createdAt),
                      style: TextStyle(
                        color: TemaApp.colorTextoSecundario,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _obtenerIcono(String tipo) {
    switch (tipo) {
      case 'stock_bajo':
        return Icons.inventory_rounded;
      case 'venta_realizada':
        return Icons.shopping_cart_rounded;
      case 'nuevo_usuario':
        return Icons.person_add_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);
    
    if (diferencia.inMinutes < 60) {
      return 'Hace ${diferencia.inMinutes} min';
    } else if (diferencia.inHours < 24) {
      return 'Hace ${diferencia.inHours} h';
    } else if (diferencia.inDays < 7) {
      return 'Hace ${diferencia.inDays} días';
    } else {
      return DateFormat('dd/MM/yy').format(fecha);
    }
  }
}
