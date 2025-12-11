// Pantalla de Productos
// Catálogo de productos con búsqueda, filtros y diseño moderno con animaciones

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../proveedores/proveedor_idioma.dart';
import '../../servicios/servicio_productos.dart';
import '../../componentes/buscador_glow.dart';
import '../../servicios/servicio_categorias.dart';
import '../../modelos/producto.dart';
import '../../componentes/shimmer_lista.dart';

class PantallaProductos extends StatefulWidget {
  const PantallaProductos({super.key});

  @override
  State<PantallaProductos> createState() => _PantallaProductosState();
}

class _PantallaProductosState extends State<PantallaProductos> with SingleTickerProviderStateMixin {
  String _busqueda = '';
  String? _categoriaFiltro;
  bool _vistaGrid = true;
  bool _soloStockBajo = false;
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _mostrarSombra = false;
  final TextEditingController _busquedaController = TextEditingController();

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

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    await Future.wait([
      context.read<ServicioProductos>().cargarProductos(),
      context.read<ServicioCategorias>().cargarCategorias(),
    ]);
  }

  List<Producto> _filtrarProductos(List<Producto> productos) {
    var filtrados = productos;
    
    if (_soloStockBajo) {
      filtrados = filtrados.where((p) => p.stockBajo).toList();
    }
    
    if (_categoriaFiltro != null) {
      filtrados = filtrados.where((p) => p.categoriaId == _categoriaFiltro).toList();
    }
    
    if (_busqueda.isNotEmpty) {
      filtrados = filtrados.where((p) =>
        p.nombre.toLowerCase().contains(_busqueda.toLowerCase()) ||
        (p.codigoBarras?.contains(_busqueda) ?? false)
      ).toList();
    }
    
    return filtrados;
  }

  @override
  Widget build(BuildContext context) {
    final productosService = context.watch<ServicioProductos>();
    final categoriasService = context.watch<ServicioCategorias>();
    final productos = _filtrarProductos(productosService.productos);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/productos/nuevo'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo Producto'),
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // AppBar con gradiente animado
          _buildAppBar(productosService),
          
          // Header con estadísticas y búsqueda
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _headerAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.3),
                  end: Offset.zero,
                ).animate(_headerAnimation),
                child: _buildHeader(productosService, categoriasService),
              ),
            ),
          ),
          
          // Grid/Lista de productos
          productosService.cargando
              ? const SliverFillRemaining(child: ShimmerLista())
              : productos.isEmpty
                  ? SliverFillRemaining(child: _buildVacio())
                  : _vistaGrid
                      ? SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.68,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return FadeInUp(
                                  delay: Duration(milliseconds: 50 + (index * 30)),
                                  duration: const Duration(milliseconds: 400),
                                  child: _buildTarjetaProductoGrid(productos[index]),
                                );
                              },
                              childCount: productos.length,
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return FadeInUp(
                                  delay: Duration(milliseconds: 50 + (index * 30)),
                                  duration: const Duration(milliseconds: 400),
                                  child: _buildTarjetaProductoLista(productos[index]),
                                );
                              },
                              childCount: productos.length,
                            ),
                          ),
                        ),
        ],
      ),
    );
  }

  Widget _buildAppBar(ServicioProductos productosService) {
    return SliverAppBar(
      expandedHeight: 140,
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
                Color(0xFF10B981),
                Color(0xFF059669),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.watch<ProveedorIdioma>().traducir('Catálogo', 'Catalog'),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${productosService.totalProductos} ${context.watch<ProveedorIdioma>().t('products').toLowerCase()}',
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
                              _vistaGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
                              () => setState(() => _vistaGrid = !_vistaGrid),
                            ),
                            const SizedBox(width: 8),
                            _buildIconButton(
                              Icons.category_rounded,
                              () => context.push('/productos/categorias'),
                            ),
                            const SizedBox(width: 8),
                            _buildIconButton(
                              Icons.refresh_rounded,
                              _cargarDatos,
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

  Widget _buildHeader(ServicioProductos productosService, ServicioCategorias categoriasService) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Tarjetas de estadísticas
          Row(
            children: [
              Expanded(
                child: FadeInLeft(
                  delay: const Duration(milliseconds: 200),
                  child: _buildTarjetaEstadistica(
                    context.watch<ProveedorIdioma>().traducir('Productos Activos', 'Active Products'),
                    productosService.productosActivos,
                    const Color(0xFF10B981),
                    Icons.inventory_2_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 200),
                  child: _buildTarjetaEstadistica(
                    context.watch<ProveedorIdioma>().traducir('Stock Bajo', 'Low Stock'),
                    productosService.productosStockBajo.length,
                    TemaApp.colorAdvertencia,
                    Icons.warning_amber_rounded,
                    onTap: () => setState(() => _soloStockBajo = !_soloStockBajo),
                    activo: _soloStockBajo,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Valor del inventario
          FadeInUp(
            delay: const Duration(milliseconds: 250),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    TemaApp.colorPrimario.withOpacity(0.15),
                    TemaApp.colorSecundario.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: TemaApp.colorPrimario.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: TemaApp.colorPrimario.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.euro_rounded, color: TemaApp.colorPrimario, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.watch<ProveedorIdioma>().traducir('Valor del Inventario', 'Inventory Value'),
                          style: TextStyle(
                            color: TemaApp.colorTextoSecundario,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: productosService.valorInventario),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Text(
                              '€${value.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: TemaApp.colorPrimario,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Barra de búsqueda con efecto glow
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: BuscadorGlow(
              controller: _busquedaController,
              hintText: context.watch<ProveedorIdioma>().traducir('Buscar producto o código de barras...', 'Search product or barcode...'),
              onChanged: (v) => setState(() => _busqueda = v),
              onClear: () {
                _busquedaController.clear();
                setState(() => _busqueda = '');
              },
              suffixIcon: IconButton(
                icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white54),
                onPressed: () {}, // TODO: Escanear código
                tooltip: context.watch<ProveedorIdioma>().traducir('Escanear código', 'Scan code'),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Chips de categorías
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildChipCategoria(null, 'Todas', null),
                  ...categoriasService.categoriasActivas.map((cat) =>
                    _buildChipCategoria(cat.id, cat.nombre, cat.colorFlutter),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTarjetaEstadistica(String titulo, int valor, Color color, IconData icono, {VoidCallback? onTap, bool activo = false}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(activo ? 0.3 : 0.15),
              color.withOpacity(activo ? 0.15 : 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(activo ? 0.6 : 0.3),
            width: activo ? 2 : 1,
          ),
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
                if (onTap != null)
                  Icon(
                    activo ? Icons.check_circle_rounded : Icons.filter_alt_rounded,
                    color: color.withOpacity(0.6),
                    size: 18,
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
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: valor),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Text(
                  '$value',
                  style: TextStyle(
                    color: color,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipCategoria(String? id, String nombre, Color? color) {
    final seleccionado = _categoriaFiltro == id;
    final chipColor = color ?? const Color(0xFF10B981);
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(nombre),
        selected: seleccionado,
        onSelected: (_) => setState(() => _categoriaFiltro = seleccionado ? null : id),
        backgroundColor: TemaApp.colorSuperficieOscura2,
        selectedColor: chipColor.withOpacity(0.2),
        checkmarkColor: chipColor,
        labelStyle: TextStyle(
          color: seleccionado ? chipColor : TemaApp.colorTextoSecundario,
          fontWeight: seleccionado ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: seleccionado ? chipColor : TemaApp.colorBordeOscuro,
        ),
      ),
    );
  }

  Widget _buildTarjetaProductoGrid(Producto producto) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/productos/${producto.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: TemaApp.colorBordeOscuro),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagen del producto
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.2),
                        (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.05),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: producto.imagenUrl != null
                            ? ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                child: Image.network(
                                  producto.imagenUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.inventory_2_rounded,
                                    size: 48,
                                    color: (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.5),
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.inventory_2_rounded,
                                size: 48,
                                color: (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.5),
                              ),
                      ),
                      // Badge de stock bajo
                      if (producto.stockBajo)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: TemaApp.colorAdvertencia,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.warning_amber_rounded, size: 12, color: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  'Bajo',
                                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      // Badge de categoría
                      if (producto.categoria != null)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: producto.categoria!.colorFlutter.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              producto.categoria!.nombre,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Información del producto
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        producto.nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '€${producto.precio.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: producto.stockBajo
                                  ? TemaApp.colorAdvertencia.withOpacity(0.15)
                                  : TemaApp.colorExito.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${producto.stock}',
                              style: TextStyle(
                                color: producto.stockBajo ? TemaApp.colorAdvertencia : TemaApp.colorExito,
                                fontSize: 12,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTarjetaProductoLista(Producto producto) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => context.push('/productos/${producto.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TemaApp.colorBordeOscuro),
            ),
            child: Row(
              children: [
                // Imagen/Icono del producto
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.2),
                        (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: producto.imagenUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            producto.imagenUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.inventory_2_rounded,
                              size: 32,
                              color: (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.5),
                            ),
                          ),
                        )
                      : Icon(
                          Icons.inventory_2_rounded,
                          size: 32,
                          color: (producto.categoria?.colorFlutter ?? const Color(0xFF10B981)).withOpacity(0.5),
                        ),
                ),
                const SizedBox(width: 16),
                // Información
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              producto.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (producto.stockBajo)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: TemaApp.colorAdvertencia,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Stock bajo',
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (producto.categoria != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: producto.categoria!.colorFlutter.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            producto.categoria!.nombre,
                            style: TextStyle(
                              color: producto.categoria!.colorFlutter,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.inventory_outlined, size: 14, color: TemaApp.colorTextoSecundario),
                              const SizedBox(width: 4),
                              Text(
                                'Stock: ${producto.stock}',
                                style: TextStyle(
                                  color: TemaApp.colorTextoSecundario,
                                  fontSize: 12,
                                ),
                              ),
                              if (producto.codigoBarras != null) ...[
                                const SizedBox(width: 12),
                                const Icon(Icons.qr_code_rounded, size: 14, color: TemaApp.colorTextoSecundario),
                                const SizedBox(width: 4),
                                Text(
                                  producto.codigoBarras!,
                                  style: TextStyle(
                                    color: TemaApp.colorTextoSecundario,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            '€${producto.precio.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
                color: const Color(0xFF10B981).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_rounded,
                size: 64,
                color: const Color(0xFF10B981).withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _soloStockBajo ? 'Sin productos con stock bajo' : 'No hay productos',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                _soloStockBajo 
                    ? '¡Excelente! Todos tus productos tienen stock suficiente.'
                    : 'Crea tu catálogo agregando productos para comenzar a vender.',
                textAlign: TextAlign.center,
                style: TextStyle(color: TemaApp.colorTextoSecundario),
              ),
            ),
            const SizedBox(height: 24),
            if (!_soloStockBajo)
              ElevatedButton.icon(
                onPressed: () => context.push('/productos/nuevo'),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nuevo Producto'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
              ),
            if (_soloStockBajo)
              TextButton(
                onPressed: () => setState(() => _soloStockBajo = false),
                child: const Text('Ver todos los productos'),
              ),
          ],
        ),
      ),
    );
  }
}
