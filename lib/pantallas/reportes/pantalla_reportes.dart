// Pantalla de Reportes
// Generación y exportación de reportes con diseño moderno y animaciones

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../proveedores/proveedor_idioma.dart';
import '../../servicios/servicio_ventas.dart';
import '../../servicios/servicio_gastos.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../utilidades/exportar_excel.dart';
import '../../utilidades/enviar_email.dart';

class PantallaReportes extends StatefulWidget {
  const PantallaReportes({super.key});

  @override
  State<PantallaReportes> createState() => _PantallaReportesState();
}

class _PantallaReportesState extends State<PantallaReportes> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  DateTime _fechaInicio = DateTime.now().subtract(const Duration(days: 30));
  DateTime _fechaFin = DateTime.now();
  int _periodoSeleccionado = 1; // 0: Hoy, 1: 30 días, 2: Este mes, 3: Personalizado
  final ScrollController _scrollController = ScrollController();
  bool _mostrarSombra = false;
  bool _exportando = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
    
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cargarDatos();
    });
  }

  void _onScroll() {
    final mostrar = _scrollController.offset > 10;
    if (mostrar != _mostrarSombra) {
      setState(() => _mostrarSombra = mostrar);
    }
  }

  Future<void> _cargarDatos() async {
    await Future.wait([
      context.read<ServicioVentas>().cargarVentas(fechaInicio: _fechaInicio, fechaFin: _fechaFin),
      context.read<ServicioGastos>().cargarGastos(fechaInicio: _fechaInicio, fechaFin: _fechaFin),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _cambiarPeriodo(int periodo) {
    final ahora = DateTime.now();
    setState(() {
      _periodoSeleccionado = periodo;
      switch (periodo) {
        case 0: // Hoy
          _fechaInicio = DateTime(ahora.year, ahora.month, ahora.day);
          _fechaFin = ahora;
          break;
        case 1: // 30 días
          _fechaInicio = ahora.subtract(const Duration(days: 30));
          _fechaFin = ahora;
          break;
        case 2: // Este mes
          _fechaInicio = DateTime(ahora.year, ahora.month, 1);
          _fechaFin = ahora;
          break;
        case 3: // Personalizado - no cambiar fechas
          break;
      }
    });
    _cargarDatos();
  }

  @override
  Widget build(BuildContext context) {
    final ventasService = context.watch<ServicioVentas>();
    final gastosService = context.watch<ServicioGastos>();
    final authService = context.watch<ServicioAutenticacion>();
    
    final puedeExportar = authService.usuarioActual?.puedeExportar ?? false;

    return Scaffold(
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // AppBar con gradiente
          _buildAppBar(puedeExportar),
        ],
        body: Column(
          children: [
            // Header con selector de período y fechas
            FadeTransition(
              opacity: _headerAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.3),
                  end: Offset.zero,
                ).animate(_headerAnimation),
                child: _buildHeader(),
              ),
            ),
            
            // Tabs
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  bottom: BorderSide(color: TemaApp.colorBordeOscuro),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: TemaApp.colorPrimario,
                unselectedLabelColor: TemaApp.colorTextoSecundario,
                indicatorColor: TemaApp.colorPrimario,
                indicatorWeight: 3,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.dashboard_rounded, size: 20),
                    text: context.watch<ProveedorIdioma>().t('summary'),
                  ),
                  Tab(
                    icon: const Icon(Icons.trending_up_rounded, size: 20),
                    text: context.watch<ProveedorIdioma>().t('sales'),
                  ),
                  Tab(
                    icon: const Icon(Icons.trending_down_rounded, size: 20),
                    text: context.watch<ProveedorIdioma>().t('expenses'),
                  ),
                ],
              ),
            ),
            
            // Contenido de pestañas
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildResumen(ventasService, gastosService),
                  _buildVentas(ventasService),
                  _buildGastos(gastosService),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(bool puedeExportar) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      elevation: _mostrarSombra ? 4 : 0,
      backgroundColor: TemaApp.colorFondoOscuro,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF6366F1),
                Color(0xFF8B5CF6),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FadeInLeft(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.watch<ProveedorIdioma>().t('reports'),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          context.watch<ProveedorIdioma>().traducir('Análisis financiero', 'Financial analysis'),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FadeInRight(
                    child: Row(
                      children: [
                        _buildIconButton(
                          Icons.share_rounded,
                          () => _mostrarOpcionesExportar(),
                          tooltip: context.watch<ProveedorIdioma>().traducir('Compartir', 'Share'),
                        ),
                        const SizedBox(width: 8),
                        _buildIconButton(
                          Icons.refresh_rounded,
                          _cargarDatos,
                          tooltip: context.watch<ProveedorIdioma>().traducir('Actualizar', 'Refresh'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed, {String? tooltip}) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Chips de período rápido
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildChipPeriodo(0, context.watch<ProveedorIdioma>().t('today'), Icons.today_rounded),
                  _buildChipPeriodo(1, context.watch<ProveedorIdioma>().traducir('30 días', '30 days'), Icons.date_range_rounded),
                  _buildChipPeriodo(2, context.watch<ProveedorIdioma>().t('this_month'), Icons.calendar_month_rounded),
                  _buildChipPeriodo(3, context.watch<ProveedorIdioma>().traducir('Personalizado', 'Custom'), Icons.edit_calendar_rounded),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Selector de fechas
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Row(
              children: [
                Expanded(
                  child: _buildSelectorFecha(
                    context.watch<ProveedorIdioma>().traducir('Desde', 'From'),
                    _fechaInicio,
                    () => _seleccionarFecha(true),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: TemaApp.colorPrimario.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded, size: 18, color: TemaApp.colorPrimario),
                  ),
                ),
                Expanded(
                  child: _buildSelectorFecha(
                    context.watch<ProveedorIdioma>().traducir('Hasta', 'To'),
                    _fechaFin,
                    () => _seleccionarFecha(false),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipPeriodo(int index, String label, IconData icon) {
    final seleccionado = _periodoSeleccionado == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: seleccionado ? Colors.white : TemaApp.colorTextoSecundario),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        selected: seleccionado,
        onSelected: (_) => _cambiarPeriodo(index),
        backgroundColor: TemaApp.colorSuperficieOscura2,
        selectedColor: const Color(0xFF6366F1),
        checkmarkColor: Colors.white,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: seleccionado ? Colors.white : TemaApp.colorTextoSecundario,
          fontWeight: seleccionado ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: seleccionado ? const Color(0xFF6366F1) : TemaApp.colorBordeOscuro,
        ),
      ),
    );
  }

  Widget _buildSelectorFecha(String label, DateTime fecha, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TemaApp.colorSuperficieOscura2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: TemaApp.colorBordeOscuro),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 18, color: TemaApp.colorTextoSecundario),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: TemaApp.colorTextoSecundario,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('dd MMM yyyy', 'es').format(fecha),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumen(ServicioVentas ventas, ServicioGastos gastos) {
    final totalVentas = ventas.ventas.fold(0.0, (sum, v) => sum + v.total);
    final totalGastos = gastos.gastos.fold(0.0, (sum, g) => sum + g.importeTotal);
    final ganancia = totalVentas - totalGastos;
    final margen = totalVentas > 0 ? (ganancia / totalVentas * 100) : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Tarjetas principales
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: Row(
              children: [
                Expanded(
                  child: _buildTarjetaResumenModerna(
                    context.watch<ProveedorIdioma>().traducir('Total Ventas', 'Total Sales'),
                    totalVentas,
                    ventas.ventas.length,
                    TemaApp.colorExito,
                    Icons.trending_up_rounded,
                    context.watch<ProveedorIdioma>().t('sales').toLowerCase(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTarjetaResumenModerna(
                    context.watch<ProveedorIdioma>().traducir('Total Gastos', 'Total Expenses'),
                    totalGastos,
                    gastos.gastos.length,
                    TemaApp.colorError,
                    Icons.trending_down_rounded,
                    context.watch<ProveedorIdioma>().t('expenses').toLowerCase(),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Tarjeta de ganancia neta
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: ganancia >= 0
                      ? [const Color(0xFF10B981).withOpacity(0.15), const Color(0xFF059669).withOpacity(0.05)]
                      : [TemaApp.colorError.withOpacity(0.15), TemaApp.colorError.withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ganancia >= 0 ? const Color(0xFF10B981).withOpacity(0.3) : TemaApp.colorError.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ganancia >= 0 ? const Color(0xFF10B981).withOpacity(0.2) : TemaApp.colorError.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      ganancia >= 0 ? Icons.account_balance_wallet_rounded : Icons.warning_amber_rounded,
                      color: ganancia >= 0 ? const Color(0xFF10B981) : TemaApp.colorError,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.watch<ProveedorIdioma>().traducir('Ganancia Neta', 'Net Profit'),
                          style: TextStyle(
                            color: TemaApp.colorTextoSecundario,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: ganancia),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Text(
                              '€${value.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: ganancia >= 0 ? const Color(0xFF10B981) : TemaApp.colorError,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: ganancia >= 0 ? const Color(0xFF10B981).withOpacity(0.2) : TemaApp.colorError.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          ganancia >= 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          size: 16,
                          color: ganancia >= 0 ? const Color(0xFF10B981) : TemaApp.colorError,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${margen.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: ganancia >= 0 ? const Color(0xFF10B981) : TemaApp.colorError,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Gráfico de comparativa
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: TemaApp.colorBordeOscuro),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.watch<ProveedorIdioma>().traducir('Distribución', 'Distribution'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${ventas.ventas.length + gastos.gastos.length} ${context.watch<ProveedorIdioma>().traducir('registros', 'records')}',
                          style: const TextStyle(
                            color: Color(0xFF6366F1),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 200,
                    child: totalVentas == 0 && totalGastos == 0
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.pie_chart_outline_rounded, size: 48, color: TemaApp.colorTextoSecundario.withOpacity(0.5)),
                                const SizedBox(height: 12),
                                Text(
                                  context.watch<ProveedorIdioma>().t('no_data'),
                                  style: TextStyle(color: TemaApp.colorTextoSecundario),
                                ),
                              ],
                            ),
                          )
                        : Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: PieChart(
                                  PieChartData(
                                    sections: [
                                      PieChartSectionData(
                                        value: totalVentas,
                                        title: '',
                                        color: TemaApp.colorExito,
                                        radius: 50,
                                        badgeWidget: _buildBadgeGrafico(Icons.trending_up_rounded, TemaApp.colorExito),
                                        badgePositionPercentageOffset: 1.3,
                                      ),
                                      PieChartSectionData(
                                        value: totalGastos,
                                        title: '',
                                        color: TemaApp.colorError,
                                        radius: 50,
                                        badgeWidget: _buildBadgeGrafico(Icons.trending_down_rounded, TemaApp.colorError),
                                        badgePositionPercentageOffset: 1.3,
                                      ),
                                    ],
                                    sectionsSpace: 4,
                                    centerSpaceRadius: 35,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _buildLeyendaGrafico(context.watch<ProveedorIdioma>().t('sales'), totalVentas, TemaApp.colorExito),
                                    const SizedBox(height: 16),
                                    _buildLeyendaGrafico(context.watch<ProveedorIdioma>().t('expenses'), totalGastos, TemaApp.colorError),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Estadísticas adicionales
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: Row(
              children: [
                Expanded(
                  child: _buildMiniEstadistica(
                    context.watch<ProveedorIdioma>().traducir('Promedio Venta', 'Avg. Sale'),
                    ventas.ventas.isNotEmpty ? totalVentas / ventas.ventas.length : 0,
                    Icons.shopping_cart_rounded,
                    const Color(0xFF6366F1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMiniEstadistica(
                    context.watch<ProveedorIdioma>().traducir('Promedio Gasto', 'Avg. Expense'),
                    gastos.gastos.isNotEmpty ? totalGastos / gastos.gastos.length : 0,
                    Icons.receipt_long_rounded,
                    const Color(0xFFF59E0B),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildBadgeGrafico(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 14),
    );
  }

  Widget _buildLeyendaGrafico(String label, double valor, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: TemaApp.colorTextoSecundario,
                  fontSize: 12,
                ),
              ),
              Text(
                '€${valor.toStringAsFixed(2)}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTarjetaResumenModerna(String titulo, double valor, int cantidad, Color color, IconData icono, String tipo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: color, size: 22),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$cantidad $tipo',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            titulo,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: valor),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Text(
                '€${value.toStringAsFixed(2)}',
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMiniEstadistica(String titulo, double valor, IconData icono, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.colorBordeOscuro),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    color: TemaApp.colorTextoSecundario,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '€${valor.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVentas(ServicioVentas ventas) {
    if (ventas.ventas.isEmpty) {
      return _buildVacioTab('ventas', Icons.trending_up_rounded, TemaApp.colorExito);
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ventas.ventas.length,
      itemBuilder: (context, index) {
        final venta = ventas.ventas[index];
        return FadeInUp(
          delay: Duration(milliseconds: 50 + (index * 30)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: TemaApp.colorBordeOscuro),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF059669)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.receipt_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              venta.numeroVenta ?? 'Venta #${index + 1}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded, size: 14, color: TemaApp.colorTextoSecundario),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('dd MMM yyyy, HH:mm', 'es').format(venta.fecha),
                                  style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            venta.totalFormateado(),
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          if (venta.metodoPago != null)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: TemaApp.colorPrimario.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                venta.metodoPago!.nombre,
                                style: const TextStyle(
                                  color: TemaApp.colorPrimario,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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
      },
    );
  }

  Widget _buildGastos(ServicioGastos gastos) {
    if (gastos.gastos.isEmpty) {
      return _buildVacioTab('gastos', Icons.trending_down_rounded, TemaApp.colorError);
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gastos.gastos.length,
      itemBuilder: (context, index) {
        final gasto = gastos.gastos[index];
        return FadeInUp(
          delay: Duration(milliseconds: 50 + (index * 30)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: TemaApp.colorBordeOscuro),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEF4444), Color(0xFFF97316)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gasto.descripcion,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded, size: 14, color: TemaApp.colorTextoSecundario),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('dd MMM yyyy', 'es').format(gasto.fecha),
                                  style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                                ),
                                if (gasto.categoria != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: TemaApp.colorAdvertencia.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      gasto.categoria!,
                                      style: TextStyle(
                                        color: TemaApp.colorAdvertencia,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Text(
                        gasto.importeTotalFormateado(),
                        style: const TextStyle(
                          color: TemaApp.colorError,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVacioTab(String tipo, IconData icono, Color color) {
    return Center(
      child: FadeInUp(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 48, color: color.withOpacity(0.5)),
            ),
            const SizedBox(height: 20),
            Text(
              'Sin $tipo en este período',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Prueba seleccionando otro rango de fechas',
              style: TextStyle(color: TemaApp.colorTextoSecundario),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _seleccionarFecha(bool esInicio) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: esInicio ? _fechaInicio : _fechaFin,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xFF6366F1),
            ),
          ),
          child: child!,
        );
      },
    );
    if (fecha != null) {
      setState(() {
        _periodoSeleccionado = 3; // Personalizado
        if (esInicio) {
          _fechaInicio = fecha;
        } else {
          _fechaFin = fecha;
        }
      });
      _cargarDatos();
    }
  }

  void _mostrarOpcionesExportar() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: TemaApp.colorBordeOscuro,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Exportar Reporte',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selecciona el formato de exportación',
                  style: TextStyle(color: TemaApp.colorTextoSecundario),
                ),
                const SizedBox(height: 24),
                _buildOpcionExportar(
                  'Exportar a Excel',
                  'Archivo .xlsx con todos los datos',
                  Icons.table_chart_rounded,
                  const Color(0xFF10B981),
                  () {
                    Navigator.pop(context);
                    _exportarExcel();
                  },
                ),
                const SizedBox(height: 12),
                _buildOpcionExportar(
                  'Enviar por Email',
                  'Envía el reporte a tu correo',
                  Icons.email_rounded,
                  const Color(0xFF6366F1),
                  () {
                    Navigator.pop(context);
                    _enviarEmail();
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOpcionExportar(String titulo, String subtitulo, IconData icono, Color color, VoidCallback onTap) {
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: TextStyle(
                        color: TemaApp.colorTextoSecundario,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: color, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportarExcel() async {
    setState(() => _exportando = true);
    
    try {
      final ventas = context.read<ServicioVentas>().ventas;
      final gastos = context.read<ServicioGastos>().gastos;
      
      await ExportarExcel.exportarReporte(
        ventas: ventas,
        gastos: gastos,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 12),
                Text('Reporte exportado correctamente'),
              ],
            ),
            backgroundColor: TemaApp.colorExito,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Error al exportar: $e')),
              ],
            ),
            backgroundColor: TemaApp.colorError,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  Future<void> _enviarEmail() async {
    await EnviarEmail.enviarReporte(context);
  }
}
