// Utilidad para Exportar Excel
// Genera archivos Excel con datos de ventas y gastos

import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

import '../modelos/venta.dart';
import '../modelos/gasto.dart';

class ExportarExcel {
  /// Exportar reporte completo de ventas y gastos
  static Future<String?> exportarReporte({
    required List<Venta> ventas,
    required List<Gasto> gastos,
    required DateTime fechaInicio,
    required DateTime fechaFin,
  }) async {
    try {
      final excel = Excel.createExcel();
      final formatoFecha = DateFormat('dd/MM/yyyy');
      final formatoFechaHora = DateFormat('dd/MM/yyyy HH:mm');

      // Hoja de Resumen
      final resumen = excel['Resumen'];
      resumen.appendRow([
        TextCellValue('REPORTE MarketMove S.L'),
      ]);
      resumen.appendRow([
        TextCellValue('Período: ${formatoFecha.format(fechaInicio)} - ${formatoFecha.format(fechaFin)}'),
      ]);
      resumen.appendRow([TextCellValue('')]);
      
      final totalVentas = ventas.fold(0.0, (sum, v) => sum + v.total);
      final totalGastos = gastos.fold(0.0, (sum, g) => sum + g.importeTotal);
      final ganancia = totalVentas - totalGastos;
      
      resumen.appendRow([TextCellValue('Total Ventas:'), DoubleCellValue(totalVentas)]);
      resumen.appendRow([TextCellValue('Total Gastos:'), DoubleCellValue(totalGastos)]);
      resumen.appendRow([TextCellValue('Ganancia Neta:'), DoubleCellValue(ganancia)]);
      resumen.appendRow([TextCellValue('')]);
      resumen.appendRow([TextCellValue('Cantidad de Ventas:'), IntCellValue(ventas.length)]);
      resumen.appendRow([TextCellValue('Cantidad de Gastos:'), IntCellValue(gastos.length)]);

      // Hoja de Ventas
      final ventasSheet = excel['Ventas'];
      ventasSheet.appendRow([
        TextCellValue('Número'),
        TextCellValue('Fecha'),
        TextCellValue('Total'),
        TextCellValue('Método Pago'),
        TextCellValue('Estado'),
        TextCellValue('Productos'),
        TextCellValue('Comentarios'),
      ]);
      
      for (final venta in ventas) {
        ventasSheet.appendRow([
          TextCellValue(venta.numeroVenta ?? ''),
          TextCellValue(formatoFechaHora.format(venta.fecha)),
          DoubleCellValue(venta.total),
          TextCellValue(venta.nombreMetodoPago),
          TextCellValue(venta.estadoFormateado),
          IntCellValue(venta.cantidadTotal),
          TextCellValue(venta.comentarios ?? ''),
        ]);
      }

      // Hoja de Gastos
      final gastosSheet = excel['Gastos'];
      gastosSheet.appendRow([
        TextCellValue('Número'),
        TextCellValue('Fecha'),
        TextCellValue('Descripción'),
        TextCellValue('Importe'),
        TextCellValue('Cantidad'),
        TextCellValue('Total'),
        TextCellValue('Categoría'),
        TextCellValue('Método Pago'),
        TextCellValue('Comentarios'),
      ]);
      
      for (final gasto in gastos) {
        gastosSheet.appendRow([
          TextCellValue(gasto.numeroGasto ?? ''),
          TextCellValue(formatoFechaHora.format(gasto.fecha)),
          TextCellValue(gasto.descripcion),
          DoubleCellValue(gasto.importe),
          IntCellValue(gasto.cantidad),
          DoubleCellValue(gasto.importeTotal),
          TextCellValue(gasto.categoria ?? ''),
          TextCellValue(gasto.nombreMetodoPago),
          TextCellValue(gasto.comentarios ?? ''),
        ]);
      }

      // Eliminar hoja por defecto
      excel.delete('Sheet1');

      // Guardar archivo
      final bytes = excel.save();
      if (bytes == null) return null;

      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'Reporte_CRM_${DateFormat('yyyyMMdd').format(DateTime.now())}.xlsx';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);

      // Compartir archivo
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Reporte MarketMove S.L',
        text: 'Reporte del ${formatoFecha.format(fechaInicio)} al ${formatoFecha.format(fechaFin)}',
      );

      return file.path;
    } catch (e) {
      print('Error exportando Excel: $e');
      return null;
    }
  }

  /// Exportar solo ventas
  static Future<String?> exportarVentas(List<Venta> ventas) async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Ventas'];
      final formatoFechaHora = DateFormat('dd/MM/yyyy HH:mm');

      sheet.appendRow([
        TextCellValue('Número'),
        TextCellValue('Fecha'),
        TextCellValue('Total'),
        TextCellValue('Método Pago'),
        TextCellValue('Estado'),
        TextCellValue('Productos'),
      ]);
      
      for (final venta in ventas) {
        sheet.appendRow([
          TextCellValue(venta.numeroVenta ?? ''),
          TextCellValue(formatoFechaHora.format(venta.fecha)),
          DoubleCellValue(venta.total),
          TextCellValue(venta.nombreMetodoPago),
          TextCellValue(venta.estadoFormateado),
          IntCellValue(venta.cantidadTotal),
        ]);
      }

      excel.delete('Sheet1');

      final bytes = excel.save();
      if (bytes == null) return null;

      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'Ventas_${DateFormat('yyyyMMdd').format(DateTime.now())}.xlsx';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);

      await Share.shareXFiles([XFile(file.path)], subject: 'Ventas MarketMove S.L');

      return file.path;
    } catch (e) {
      print('Error exportando ventas: $e');
      return null;
    }
  }

  /// Exportar solo gastos
  static Future<String?> exportarGastos(List<Gasto> gastos) async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Gastos'];
      final formatoFecha = DateFormat('dd/MM/yyyy');

      sheet.appendRow([
        TextCellValue('Número'),
        TextCellValue('Fecha'),
        TextCellValue('Descripción'),
        TextCellValue('Importe'),
        TextCellValue('Categoría'),
      ]);
      
      for (final gasto in gastos) {
        sheet.appendRow([
          TextCellValue(gasto.numeroGasto ?? ''),
          TextCellValue(formatoFecha.format(gasto.fecha)),
          TextCellValue(gasto.descripcion),
          DoubleCellValue(gasto.importeTotal),
          TextCellValue(gasto.categoria ?? ''),
        ]);
      }

      excel.delete('Sheet1');

      final bytes = excel.save();
      if (bytes == null) return null;

      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'Gastos_${DateFormat('yyyyMMdd').format(DateTime.now())}.xlsx';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);

      await Share.shareXFiles([XFile(file.path)], subject: 'Gastos MarketMove S.L');

      return file.path;
    } catch (e) {
      print('Error exportando gastos: $e');
      return null;
    }
  }
}
