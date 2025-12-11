// Pantalla de Gastos
// Lista de gastos con filtros, búsqueda y diseño moderno con animaciones

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../proveedores/proveedor_idioma.dart';
import '../../servicios/servicio_gastos.dart';
import '../../componentes/buscador_glow.dart';
import '../../modelos/gasto.dart';
import '../../componentes/tarjeta_gasto.dart';
import '../../componentes/filtro_fecha.dart';
import '../../componentes/shimmer_lista.dart';

class PantallaGastos extends StatefulWidget {
  const PantallaGastos({super.key});

  @override
  State<PantallaGastos> createState() => _PantallaGastosState();
}

class _PantallaGastosState extends State<PantallaGastos> with SingleTickerProviderStateMixin {
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  String? _categoriaFiltro;
  String _busqueda = '';
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _mostrarSombra = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
    
    _scrollController.addListener(_onScroll);
    _cargarGastos();
  }

  void _onScroll() {
    final mostrar = _scrollController.offset > 10;
    if (mostrar != _mostrarSombra) {
      setState(() => _mostrarSombra = mostrar);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _cargarGastos() async {
    await context.read<ServicioGastos>().cargarGastos(
      fechaInicio: _fechaInicio,
      fechaFin: _fechaFin,
      categoria: _categoriaFiltro,
    );
    await context.read<ServicioGastos>().cargarGastosHoy();
    await context.read<ServicioGastos>().cargarEstadisticasMes();
  }

  List<Gasto> _filtrarGastos(List<Gasto> gastos) {
    if (_busqueda.isEmpty) return gastos;
    return gastos.where((g) =>
      g.descripcion.toLowerCase().contains(_busqueda.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final gastosService = context.watch<ServicioGastos>();
    final gastos = _filtrarGastos(gastosService.gastos);

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // AppBar con gradiente animado
          _buildAppBar(),
          
          // Header con estadísticas
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _headerAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.3),
                  end: Offset.zero,
                ).animate(_headerAnimation),
                child: _buildHeader(gastosService),
              ),
            ),
          ),
          
          // Lista de gastos
          gastosService.cargando
              ? const SliverFillRemaining(child: ShimmerLista())
              : gastos.isEmpty
                  ? SliverFillRemaining(child: _buildVacio())
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return FadeInUp(
                              delay: Duration(milliseconds: 50 + (index * 30)),
                              duration: const Duration(milliseconds: 400),
                              child: _buildTarjetaGastoModerna(gastos[index], index),
                            );
                          },
                          childCount: gastos.length,
                        ),
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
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
                Color(0xFFEF4444),
                Color(0xFFF97316),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FadeInLeft(
                        child: Text(
                          context.watch<ProveedorIdioma>().t('expenses'),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      FadeInRight(
                        child: Row(
                          children: [
                            _buildIconButton(
                              Icons.filter_list_rounded,
                              _mostrarFiltros,
                            ),
                            const SizedBox(width: 8),
                            _buildIconButton(
                              Icons.refresh_rounded,
                              _cargarGastos,
                            ),
                          ],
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
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed) {
    return Material(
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
    );
  }

  Widget _buildHeader(ServicioGastos gastosService) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Barra de búsqueda con efecto glow
          BuscadorGlow(
            hintText: context.watch<ProveedorIdioma>().traducir('Buscar por descripción...', 'Search by description...'),
            onChanged: (v) => setState(() => _busqueda = v),
            onClear: () => setState(() => _busqueda = ''),
            showFilterIcon: true,
            onFilterTap: _mostrarFiltros,
          ),
          
          const SizedBox(height: 20),
          
          // Tarjetas de resumen con animación
          Row(
            children: [
              Expanded(
                child: FadeInLeft(
                  delay: const Duration(milliseconds: 200),
                  child: _buildTarjetaResumen(
                    context.watch<ProveedorIdioma>().traducir('Gastos Hoy', 'Expenses Today'),
                    gastosService.gastosTotalHoy,
                    gastosService.cantidadGastosHoy,
                    TemaApp.colorError,
                    Icons.today_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 200),
                  child: _buildTarjetaResumen(
                    context.watch<ProveedorIdioma>().t('this_month'),
                    gastosService.gastosTotalMes,
                    gastosService.cantidadGastosMes,
                    TemaApp.colorAdvertencia,
                    Icons.calendar_month_rounded,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Chips de categorías
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _buildChipsCategorias(gastosService),
          ),
        ],
      ),
    );
  }

  Widget _buildChipsCategorias(ServicioGastos gastosService) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildChipCategoria(context.watch<ProveedorIdioma>().traducir('Todas', 'All'), null),
          ...gastosService.categoriasPredefinidas.map((cat) => _buildChipCategoria(cat, cat)),
        ],
      ),
    );
  }

  Widget _buildChipCategoria(String label, String? categoria) {
    final seleccionada = _categoriaFiltro == categoria;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: seleccionada,
        onSelected: (selected) {
          setState(() => _categoriaFiltro = selected ? categoria : null);
          _cargarGastos();
        },
        backgroundColor: TemaApp.colorSuperficieOscura2,
        selectedColor: TemaApp.colorError.withOpacity(0.2),
        checkmarkColor: TemaApp.colorError,
        labelStyle: TextStyle(
          color: seleccionada ? TemaApp.colorError : TemaApp.colorTextoSecundario,
          fontWeight: seleccionada ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: seleccionada ? TemaApp.colorError : TemaApp.colorBordeOscuro,
        ),
      ),
    );
  }

  Widget _buildTarjetaResumen(String titulo, double valor, int cantidad, Color color, IconData icono) {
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icono, color: color, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$cantidad gastos',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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

  Widget _buildTarjetaGastoModerna(Gasto gasto, int index) {
    final formatter = DateFormat('dd MMM yyyy, HH:mm', 'es');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => context.push('/gastos/${gasto.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TemaApp.colorBordeOscuro),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Icono con gradiente
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEF4444), Color(0xFFF97316)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getIconoCategoria(gasto.categoria),
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Información del gasto
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  gasto.descripcion,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (gasto.categoria != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: TemaApp.colorAdvertencia.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    gasto.categoria!,
                                    style: TextStyle(
                                      color: TemaApp.colorAdvertencia,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: TemaApp.colorTextoSecundario,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formatter.format(gasto.fecha),
                                style: TextStyle(
                                  color: TemaApp.colorTextoSecundario,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Línea divisoria con gradiente
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        TemaApp.colorBordeOscuro.withOpacity(0),
                        TemaApp.colorBordeOscuro,
                        TemaApp.colorBordeOscuro.withOpacity(0),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Footer con método de pago y total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getIconoMetodoPago(gasto.metodoPago?.nombre),
                          size: 16,
                          color: TemaApp.colorTextoSecundario,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          gasto.metodoPago?.nombre ?? 'Sin método',
                          style: TextStyle(
                            color: TemaApp.colorTextoSecundario,
                            fontSize: 13,
                          ),
                        ),
                        if (gasto.cantidad > 1) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: TemaApp.colorInfo.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'x${gasto.cantidad}',
                              style: TextStyle(
                                color: TemaApp.colorInfo,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Total: ',
                          style: TextStyle(
                            color: TemaApp.colorTextoSecundario,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '€${gasto.importeTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: TemaApp.colorError,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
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
    );
  }

  IconData _getIconoCategoria(String? categoria) {
    switch (categoria?.toLowerCase()) {
      case 'suministros':
        return Icons.inventory_2_rounded;
      case 'nóminas':
        return Icons.people_rounded;
      case 'alquiler':
        return Icons.home_rounded;
      case 'marketing':
        return Icons.campaign_rounded;
      case 'transporte':
        return Icons.local_shipping_rounded;
      case 'mantenimiento':
        return Icons.build_rounded;
      case 'tecnología':
        return Icons.computer_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  IconData _getIconoMetodoPago(String? metodo) {
    switch (metodo?.toLowerCase()) {
      case 'efectivo':
        return Icons.payments_rounded;
      case 'tarjeta':
        return Icons.credit_card_rounded;
      case 'transferencia':
        return Icons.account_balance_rounded;
      case 'bizum':
        return Icons.phone_android_rounded;
      default:
        return Icons.payment_rounded;
    }
  }

  Widget _buildVacio() {
    return Center(
      child: FadeInUp(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: TemaApp.colorError.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 64,
                color: TemaApp.colorError.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No hay gastos',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                'Los gastos que registres aparecerán aquí. ¡Mantén el control!',
                textAlign: TextAlign.center,
                style: TextStyle(color: TemaApp.colorTextoSecundario),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.push('/gastos/nuevo'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nuevo Gasto'),
              style: ElevatedButton.styleFrom(
                backgroundColor: TemaApp.colorError,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarFiltros() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: FiltroFecha(
          fechaInicio: _fechaInicio,
          fechaFin: _fechaFin,
          onAplicar: (inicio, fin) {
            setState(() {
              _fechaInicio = inicio;
              _fechaFin = fin;
            });
            _cargarGastos();
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
