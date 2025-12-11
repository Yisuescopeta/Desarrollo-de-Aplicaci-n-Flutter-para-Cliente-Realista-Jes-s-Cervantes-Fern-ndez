// Pantalla Dashboard
// Panel principal con métricas, gráficos y alertas

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../proveedores/proveedor_idioma.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../servicios/servicio_ventas.dart';
import '../../servicios/servicio_gastos.dart';
import '../../servicios/servicio_productos.dart';
import '../../servicios/servicio_alertas.dart';
import '../../componentes/tarjeta_metrica.dart';
import '../../componentes/tarjeta_grafico.dart';
import '../../componentes/lista_alertas.dart';
import '../../componentes/drawer_lateral.dart';

class PantallaDashboard extends StatefulWidget {
  const PantallaDashboard({super.key});

  @override
  State<PantallaDashboard> createState() => _PantallaDashboardState();
}

class _PantallaDashboardState extends State<PantallaDashboard> {
  // Datos para la gráfica de los últimos 7 días
  List<double> _ventasUltimos7Dias = List.filled(7, 0.0);
  List<double> _gastosUltimos7Dias = List.filled(7, 0.0);

  @override
  void initState() {
    super.initState();
    // Usar addPostFrameCallback para evitar llamar notifyListeners durante el build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cargarDatos();
      }
    });
  }

  Future<void> _cargarDatos() async {
    final ventasService = context.read<ServicioVentas>();
    final gastosService = context.read<ServicioGastos>();
    final productosService = context.read<ServicioProductos>();
    final alertasService = context.read<ServicioAlertas>();
    final authService = context.read<ServicioAutenticacion>();

    await Future.wait([
      ventasService.cargarVentasHoy(),
      ventasService.cargarEstadisticasMes(),
      gastosService.cargarGastosHoy(),
      gastosService.cargarEstadisticasMes(),
      productosService.cargarProductos(),
      alertasService.cargarAlertas(usuarioId: authService.usuarioActual?.id),
    ]);

    // Cargar datos para la gráfica
    final ventasGrafica = await ventasService.obtenerVentasUltimos7Dias();
    final gastosGrafica = await gastosService.obtenerGastosUltimos7Dias();
    
    if (mounted) {
      setState(() {
        _ventasUltimos7Dias = ventasGrafica;
        _gastosUltimos7Dias = gastosGrafica;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<ServicioAutenticacion>();
    final usuario = authService.usuarioActual;

    return Scaffold(
      drawer: const DrawerLateral(),
      body: Builder(
        builder: (context) => RefreshIndicator(
          onRefresh: _cargarDatos,
          child: CustomScrollView(
            slivers: [
              // AppBar personalizada
              _buildAppBar(usuario?.nombre ?? 'Usuario', context),
            
            // Contenido
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Métricas principales
                  _buildMetricasPrincipales(),
                  
                  const SizedBox(height: 24),
                  
                  // Gráfico de ventas vs gastos
                  _buildGraficoVentasGastos(),
                  
                  const SizedBox(height: 24),
                  
                  // Comparativa mensual
                  _buildComparativaMensual(),
                  
                  const SizedBox(height: 24),
                  
                  // Alertas de stock bajo
                  _buildAlertasStock(),
                  
                  const SizedBox(height: 24),
                  
                  // Últimas ventas
                  _buildUltimasVentas(),
                  
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildAppBar(String nombreUsuario, BuildContext scaffoldContext) {
    final alertasService = context.watch<ServicioAlertas>();
    
    return SliverAppBar(
      expandedHeight: 140,
      floating: false,
      pinned: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      leading: IconButton(
        icon: const Icon(Icons.menu_rounded, color: Colors.white),
        onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: TemaApp.gradienteDashboard,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(60, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeInLeft(
                            child: Text(
                              _obtenerSaludo(),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          FadeInLeft(
                            delay: const Duration(milliseconds: 100),
                            child: Text(
                              nombreUsuario,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Botón de alertas
                          FadeInRight(
                            child: Stack(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.notifications_outlined),
                                  color: Colors.white,
                                  onPressed: () => context.push('/alertas'),
                                ),
                                if (alertasService.cantidadNoLeidas > 0)
                                  Positioned(
                                    right: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: TemaApp.colorError,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${alertasService.cantidadNoLeidas}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          // Avatar
                          FadeInRight(
                            delay: const Duration(milliseconds: 100),
                            child: GestureDetector(
                              onTap: () => context.push('/perfil'),
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.white.withOpacity(0.2),
                                child: Text(
                                  nombreUsuario.isNotEmpty 
                                      ? nombreUsuario[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _obtenerSaludo() {
    final idioma = context.read<ProveedorIdioma>();
    final hora = DateTime.now().hour;
    if (hora < 12) return idioma.traducir('¡Buenos días!', 'Good morning!');
    if (hora < 18) return idioma.traducir('¡Buenas tardes!', 'Good afternoon!');
    return idioma.traducir('¡Buenas noches!', 'Good evening!');
  }

  Widget _buildMetricasPrincipales() {
    final ventasService = context.watch<ServicioVentas>();
    final gastosService = context.watch<ServicioGastos>();
    final idioma = context.watch<ProveedorIdioma>();
    
    final gananciaHoy = ventasService.ventasTotalHoy - gastosService.gastosTotalHoy;
    final gananciaMes = ventasService.ventasTotalMes - gastosService.gastosTotalMes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInDown(
          child: Text(
            idioma.t('summary'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FadeInLeft(
                delay: const Duration(milliseconds: 100),
                child: TarjetaMetrica(
                  titulo: idioma.t('today_earnings'),
                  valor: gananciaHoy,
                  icono: Icons.trending_up_rounded,
                  color: TemaApp.colorExito,
                  esMoneda: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FadeInRight(
                delay: const Duration(milliseconds: 100),
                child: TarjetaMetrica(
                  titulo: idioma.traducir('Ventas Hoy', 'Sales Today'),
                  valor: ventasService.ventasTotalHoy,
                  icono: Icons.point_of_sale_rounded,
                  color: TemaApp.colorPrimario,
                  esMoneda: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FadeInLeft(
                delay: const Duration(milliseconds: 200),
                child: TarjetaMetrica(
                  titulo: idioma.traducir('Gastos Hoy', 'Expenses Today'),
                  valor: gastosService.gastosTotalHoy,
                  icono: Icons.receipt_long_rounded,
                  color: TemaApp.colorError,
                  esMoneda: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FadeInRight(
                delay: const Duration(milliseconds: 200),
                child: TarjetaMetrica(
                  titulo: idioma.traducir('Ganancia Mes', 'Monthly Profit'),
                  valor: gananciaMes,
                  icono: Icons.calendar_month_rounded,
                  color: TemaApp.colorSecundario,
                  esMoneda: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGraficoVentasGastos() {
    final idioma = context.watch<ProveedorIdioma>();
    return FadeInUp(
      delay: const Duration(milliseconds: 300),
      child: TarjetaGrafico(
        titulo: idioma.traducir('Ventas vs Gastos', 'Sales vs Expenses'),
        subtitulo: idioma.t('last_7_days'),
        child: SizedBox(
          height: 200,
          child: _buildLineChart(),
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    // Calcular el valor máximo para el eje Y
    final maxVentas = _ventasUltimos7Dias.isEmpty ? 0.0 : _ventasUltimos7Dias.reduce((a, b) => a > b ? a : b);
    final maxGastos = _gastosUltimos7Dias.isEmpty ? 0.0 : _gastosUltimos7Dias.reduce((a, b) => a > b ? a : b);
    final maxY = (maxVentas > maxGastos ? maxVentas : maxGastos) * 1.2;
    final interval = maxY > 0 ? maxY / 4 : 500.0;

    // Obtener las etiquetas de los últimos 7 días
    final ahora = DateTime.now();
    final diasSemana = <String>[];
    for (int i = 6; i >= 0; i--) {
      final dia = ahora.subtract(Duration(days: i));
      diasSemana.add(_obtenerAbreviaturaDia(dia.weekday));
    }

    // Crear spots para ventas y gastos
    final spotsVentas = <FlSpot>[];
    final spotsGastos = <FlSpot>[];
    for (int i = 0; i < 7; i++) {
      spotsVentas.add(FlSpot(i.toDouble(), _ventasUltimos7Dias[i]));
      spotsGastos.add(FlSpot(i.toDouble(), _gastosUltimos7Dias[i]));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval > 0 ? interval : 500,
          getDrawingHorizontalLine: (value) => FlLine(
            color: TemaApp.colorBorde,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < diasSemana.length) {
                  return Text(
                    diasSemana[index],
                    style: TextStyle(
                      color: TemaApp.colorTextoSecundario,
                      fontSize: 12,
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: maxY > 0 ? maxY : 1000,
        lineBarsData: [
          // Línea de ventas con datos reales
          LineChartBarData(
            spots: spotsVentas,
            isCurved: true,
            color: TemaApp.colorPrimario,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: TemaApp.colorPrimario.withOpacity(0.1),
            ),
          ),
          // Línea de gastos con datos reales
          LineChartBarData(
            spots: spotsGastos,
            isCurved: true,
            color: TemaApp.colorError,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: TemaApp.colorError.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  String _obtenerAbreviaturaDia(int weekday) {
    final idioma = context.read<ProveedorIdioma>();
    if (idioma.esEspanol) {
      const dias = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
      return dias[weekday - 1];
    } else {
      const dias = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      return dias[weekday - 1];
    }
  }

  Widget _buildComparativaMensual() {
    final ventasService = context.watch<ServicioVentas>();
    final gastosService = context.watch<ServicioGastos>();
    final idioma = context.watch<ProveedorIdioma>();

    return FadeInUp(
      delay: const Duration(milliseconds: 400),
      child: TarjetaGrafico(
        titulo: idioma.t('monthly_comparison'),
        subtitulo: DateFormat('MMMM yyyy', idioma.esEspanol ? 'es' : 'en').format(DateTime.now()),
        child: SizedBox(
          height: 180,
          child: Row(
            children: [
              Expanded(
                child: _buildBarraMensual(
                  idioma.t('sales'),
                  ventasService.ventasTotalMes,
                  TemaApp.colorPrimario,
                  ventasService.cantidadVentasMes,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildBarraMensual(
                  idioma.t('expenses'),
                  gastosService.gastosTotalMes,
                  TemaApp.colorError,
                  gastosService.cantidadGastosMes,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildBarraMensual(
                  idioma.t('profit'),
                  ventasService.ventasTotalMes - gastosService.gastosTotalMes,
                  TemaApp.colorExito,
                  null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBarraMensual(String titulo, double valor, Color color, int? cantidad) {
    final formatoMoneda = NumberFormat.currency(locale: 'es', symbol: '€');
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          formatoMoneda.format(valor),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: color,
          ),
        ),
        if (cantidad != null)
          Text(
            '$cantidad ops.',
            style: TextStyle(
              fontSize: 12,
              color: TemaApp.colorTextoSecundario,
            ),
          ),
        const SizedBox(height: 8),
        Container(
          height: 80,
          width: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          titulo,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildAlertasStock() {
    final productosService = context.watch<ServicioProductos>();
    final productosStockBajo = productosService.productosStockBajo;
    final idioma = context.watch<ProveedorIdioma>();

    if (productosStockBajo.isEmpty) return const SizedBox.shrink();

    return FadeInUp(
      delay: const Duration(milliseconds: 500),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                idioma.t('low_stock_alerts'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/productos'),
                child: Text(idioma.t('view_all')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...productosStockBajo.take(3).map((producto) => 
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: TemaApp.colorAdvertencia.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: TemaApp.colorAdvertencia.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: TemaApp.colorAdvertencia.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: TemaApp.colorAdvertencia,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${idioma.t('stock')}: ${producto.stock} ${idioma.t('units')}',
                          style: TextStyle(
                            color: TemaApp.colorTextoSecundario,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/productos/${producto.id}'),
                    child: Text(idioma.traducir('Reponer', 'Restock')),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUltimasVentas() {
    final ventasService = context.watch<ServicioVentas>();
    final ventas = ventasService.ventasHoy;
    final idioma = context.watch<ProveedorIdioma>();

    return FadeInUp(
      delay: const Duration(milliseconds: 600),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                idioma.t('recent_sales'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/ventas'),
                child: Text(idioma.t('view_all')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (ventas.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: TemaApp.colorTextoSecundario,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      idioma.traducir('No hay ventas hoy', 'No sales today'),
                      style: TextStyle(color: TemaApp.colorTextoSecundario),
                    ),
                  ],
                ),
              ),
            )
          else
            ...ventas.take(5).map((venta) => 
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: TemaApp.sombraSuave,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: TemaApp.colorPrimario.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.receipt_rounded,
                        color: TemaApp.colorPrimario,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            venta.numeroVenta ?? 'Venta',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            DateFormat('HH:mm').format(venta.fecha),
                            style: TextStyle(
                              color: TemaApp.colorTextoSecundario,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      venta.totalFormateado(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: TemaApp.colorExito,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
