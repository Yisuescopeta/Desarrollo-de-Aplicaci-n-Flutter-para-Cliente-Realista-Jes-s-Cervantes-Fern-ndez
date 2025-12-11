// Utilidad para Enviar Email
// Envía reportes por correo electrónico

import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../servicios/servicio_ventas.dart';
import '../servicios/servicio_gastos.dart';
import '../configuracion/tema.dart';

class EnviarEmail {
  /// Mostrar diálogo para enviar reporte por email
  static Future<void> enviarReporte(BuildContext context) async {
    final emailController = TextEditingController();
    
    final resultado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enviar reporte por email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email destino',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Se generará un resumen con las ventas y gastos del período actual.',
              style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, emailController.text),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );

    if (resultado != null && resultado.isNotEmpty) {
      await _enviarEmail(context, resultado);
    }
  }

  /// Enviar email con el reporte
  static Future<void> _enviarEmail(BuildContext context, String destinatario) async {
    try {
      final ventasService = context.read<ServicioVentas>();
      final gastosService = context.read<ServicioGastos>();
      
      final formatoFecha = DateFormat('dd/MM/yyyy');
      final ahora = DateTime.now();
      
      // Calcular totales
      final totalVentas = ventasService.ventasTotalMes;
      final totalGastos = gastosService.gastosTotalMes;
      final ganancia = totalVentas - totalGastos;
      
      // Generar cuerpo del email
      final cuerpo = '''
Reporte MarketMove S.L - ${formatoFecha.format(ahora)}

RESUMEN MENSUAL
===============

Ventas totales: €${totalVentas.toStringAsFixed(2)}
Cantidad de ventas: ${ventasService.cantidadVentasMes}

Gastos totales: €${totalGastos.toStringAsFixed(2)}
Cantidad de gastos: ${gastosService.cantidadGastosMes}

GANANCIA NETA: €${ganancia.toStringAsFixed(2)}

---

RESUMEN DEL DÍA
===============

Ventas hoy: €${ventasService.ventasTotalHoy.toStringAsFixed(2)}
Gastos hoy: €${gastosService.gastosTotalHoy.toStringAsFixed(2)}

---

Este reporte fue generado automáticamente por MarketMove S.L.
      ''';

      final email = Email(
        body: cuerpo,
        subject: 'Reporte MarketMove S.L - ${formatoFecha.format(ahora)}',
        recipients: [destinatario],
        isHTML: false,
      );

      await FlutterEmailSender.send(email);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email enviado correctamente'),
            backgroundColor: TemaApp.colorExito,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error enviando email: $e'),
            backgroundColor: TemaApp.colorError,
          ),
        );
      }
    }
  }

  /// Enviar alerta de stock bajo por email
  static Future<void> enviarAlertaStock(
    String destinatario, 
    String nombreProducto, 
    int stockActual,
  ) async {
    try {
      final email = Email(
        body: '''
ALERTA DE STOCK BAJO

El producto "$nombreProducto" tiene un nivel de stock crítico.

Stock actual: $stockActual unidades

Por favor, considere reponer el inventario lo antes posible.

---
MarketMove S.L - Sistema de gestión
        ''',
        subject: 'Alerta de Stock Bajo - $nombreProducto',
        recipients: [destinatario],
        isHTML: false,
      );

      await FlutterEmailSender.send(email);
    } catch (e) {
      print('Error enviando alerta de stock: $e');
    }
  }

  /// Enviar resumen semanal programado
  static Future<void> enviarResumenSemanal(
    String destinatario, {
    required double ventasSemana,
    required double gastosSemana,
    required int productosVendidos,
  }) async {
    try {
      final ganancia = ventasSemana - gastosSemana;
      final formatoFecha = DateFormat('dd/MM/yyyy');
      final ahora = DateTime.now();
      final inicioSemana = ahora.subtract(const Duration(days: 7));

      final email = Email(
        body: '''
RESUMEN SEMANAL MarketMove S.L
${formatoFecha.format(inicioSemana)} - ${formatoFecha.format(ahora)}

===============================================

VENTAS
Total: €${ventasSemana.toStringAsFixed(2)}
Productos vendidos: $productosVendidos

GASTOS
Total: €${gastosSemana.toStringAsFixed(2)}

RESULTADO
Ganancia neta: €${ganancia.toStringAsFixed(2)}

===============================================

¡Gracias por usar MarketMove S.L!
        ''',
        subject: 'Resumen Semanal - MarketMove S.L',
        recipients: [destinatario],
        isHTML: false,
      );

      await FlutterEmailSender.send(email);
    } catch (e) {
      print('Error enviando resumen semanal: $e');
    }
  }
}
