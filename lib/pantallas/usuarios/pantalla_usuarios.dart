// Pantalla de Usuarios
// Gestión de usuarios del sistema con diseño moderno y animaciones
// Solo accesible para superadmin y dueños

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_usuarios.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../modelos/usuario.dart';
import '../../componentes/shimmer_lista.dart';

class PantallaUsuarios extends StatefulWidget {
  const PantallaUsuarios({super.key});

  @override
  State<PantallaUsuarios> createState() => _PantallaUsuariosState();
}

class _PantallaUsuariosState extends State<PantallaUsuarios> with SingleTickerProviderStateMixin {
  String _busqueda = '';
  String? _rolFiltro;
  bool _soloActivos = false;
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _busquedaController = TextEditingController();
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
      context.read<ServicioUsuarios>().cargarUsuarios(),
      context.read<ServicioUsuarios>().cargarRoles(),
    ]);
  }

  List<Usuario> _filtrarUsuarios(List<Usuario> usuarios) {
    var filtrados = usuarios;
    
    if (_soloActivos) {
      filtrados = filtrados.where((u) => u.activo).toList();
    }
    
    if (_rolFiltro != null) {
      filtrados = filtrados.where((u) => u.rol?.nombre == _rolFiltro).toList();
    }
    
    if (_busqueda.isNotEmpty) {
      final query = _busqueda.toLowerCase();
      filtrados = filtrados.where((u) =>
        u.nombre.toLowerCase().contains(query) ||
        u.email.toLowerCase().contains(query) ||
        (u.apellido?.toLowerCase().contains(query) ?? false) ||
        (u.telefono?.contains(query) ?? false)
      ).toList();
    }
    
    return filtrados;
  }

  @override
  Widget build(BuildContext context) {
    final usuariosService = context.watch<ServicioUsuarios>();
    final authService = context.watch<ServicioAutenticacion>();
    final usuarioActual = authService.usuarioActual;
    
    // Verificar permisos - solo superadmin y dueños pueden ver esta pantalla
    if (usuarioActual?.esEmpleado == true) {
      return _buildSinPermisos();
    }

    final usuarios = _filtrarUsuarios(usuariosService.usuarios);
    final esSuperAdmin = usuarioActual?.esSuperAdmin == true;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // AppBar con gradiente
          _buildAppBar(esSuperAdmin, usuariosService),
          
          // Header con estadísticas y búsqueda
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _headerAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.3),
                  end: Offset.zero,
                ).animate(_headerAnimation),
                child: _buildHeader(usuariosService, esSuperAdmin),
              ),
            ),
          ),
          
          // Lista de usuarios
          usuariosService.cargando
              ? const SliverFillRemaining(child: ShimmerLista())
              : usuarios.isEmpty
                  ? SliverFillRemaining(child: _buildVacio())
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return FadeInUp(
                              delay: Duration(milliseconds: 50 + (index * 30)),
                              duration: const Duration(milliseconds: 400),
                              child: _buildTarjetaUsuarioModerna(usuarios[index], esSuperAdmin),
                            );
                          },
                          childCount: usuarios.length,
                        ),
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildSinPermisos() {
    return Scaffold(
      body: Center(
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
                  Icons.lock_outline_rounded,
                  size: 64,
                  color: TemaApp.colorError.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Acceso Restringido',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Text(
                  'No tienes permisos para acceder a la gestión de usuarios.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TemaApp.colorTextoSecundario),
                ),
              ),
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: () => context.go('/'),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(bool esSuperAdmin, ServicioUsuarios usuariosService) {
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
                Color(0xFFEC4899),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Usuarios',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${usuariosService.totalUsuarios} registrados',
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
                            if (esSuperAdmin)
                              _buildIconButton(
                                Icons.person_add_rounded,
                                () => context.push('/usuarios/nuevo'),
                                tooltip: 'Nuevo usuario',
                              ),
                            const SizedBox(width: 8),
                            _buildIconButton(
                              Icons.refresh_rounded,
                              _cargarDatos,
                              tooltip: 'Actualizar',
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

  Widget _buildHeader(ServicioUsuarios usuariosService, bool esSuperAdmin) {
    final activos = usuariosService.usuarios.where((u) => u.activo).length;
    final inactivos = usuariosService.totalUsuarios - activos;
    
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
                    'Usuarios Activos',
                    activos,
                    TemaApp.colorExito,
                    Icons.person_rounded,
                    onTap: () => setState(() => _soloActivos = !_soloActivos),
                    activo: _soloActivos,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 200),
                  child: _buildTarjetaEstadistica(
                    'Inactivos',
                    inactivos,
                    TemaApp.colorTextoSecundario,
                    Icons.person_off_rounded,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Barra de búsqueda
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: TemaApp.colorBordeOscuro),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _busquedaController,
                onChanged: (v) => setState(() => _busqueda = v),
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre, email o teléfono...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFEC4899)),
                  suffixIcon: _busqueda.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _busquedaController.clear();
                            setState(() => _busqueda = '');
                          },
                        )
                      : null,
                  filled: false,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Chips de roles
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildChipRol(null, 'Todos', Icons.people_rounded),
                  _buildChipRol('superadmin', 'Superadmin', Icons.admin_panel_settings_rounded),
                  _buildChipRol('dueno', 'Dueños', Icons.business_rounded),
                  _buildChipRol('empleado', 'Empleados', Icons.badge_rounded),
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

  Widget _buildChipRol(String? rol, String texto, IconData icono) {
    final seleccionado = _rolFiltro == rol;
    final color = _colorRol(rol);
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 16, color: seleccionado ? Colors.white : TemaApp.colorTextoSecundario),
            const SizedBox(width: 6),
            Text(texto),
          ],
        ),
        selected: seleccionado,
        onSelected: (_) => setState(() => _rolFiltro = seleccionado ? null : rol),
        backgroundColor: TemaApp.colorSuperficieOscura2,
        selectedColor: color,
        checkmarkColor: Colors.white,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: seleccionado ? Colors.white : TemaApp.colorTextoSecundario,
          fontWeight: seleccionado ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: seleccionado ? color : TemaApp.colorBordeOscuro,
        ),
      ),
    );
  }

  Widget _buildTarjetaUsuarioModerna(Usuario usuario, bool esSuperAdmin) {
    final formatter = DateFormat('dd MMM yyyy', 'es');
    final colorRol = _colorRol(usuario.rol?.nombre);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => context.push('/usuarios/${usuario.id}'),
          onLongPress: esSuperAdmin ? () => _mostrarOpcionesUsuario(usuario) : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: !usuario.activo ? TemaApp.colorError.withOpacity(0.3) : TemaApp.colorBordeOscuro,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Avatar con indicador de estado
                    Stack(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [colorRol.withOpacity(0.3), colorRol.withOpacity(0.1)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: usuario.fotoUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    usuario.fotoUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Text(
                                        usuario.iniciales,
                                        style: TextStyle(
                                          color: colorRol,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    usuario.iniciales,
                                    style: TextStyle(
                                      color: colorRol,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: usuario.activo ? TemaApp.colorExito : TemaApp.colorError,
                              shape: BoxShape.circle,
                              border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    // Información del usuario
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  usuario.nombreCompleto,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: colorRol.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(_iconoRol(usuario.rol?.nombre), size: 12, color: colorRol),
                                    const SizedBox(width: 4),
                                    Text(
                                      usuario.rol?.nombreFormateado ?? 'Sin rol',
                                      style: TextStyle(
                                        color: colorRol,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.email_outlined, size: 14, color: TemaApp.colorTextoSecundario),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  usuario.email,
                                  style: TextStyle(
                                    color: TemaApp.colorTextoSecundario,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                // Footer con información adicional
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (usuario.telefono != null) ...[
                          Icon(Icons.phone_outlined, size: 14, color: TemaApp.colorTextoSecundario),
                          const SizedBox(width: 4),
                          Text(
                            usuario.telefono!,
                            style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Icon(Icons.calendar_today_outlined, size: 14, color: TemaApp.colorTextoSecundario),
                        const SizedBox(width: 4),
                        Text(
                          formatter.format(usuario.createdAt),
                          style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                        ),
                      ],
                    ),
                    if (!usuario.activo)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: TemaApp.colorError.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'INACTIVO',
                          style: TextStyle(
                            color: TemaApp.colorError,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (esSuperAdmin && usuario.activo)
                      Icon(Icons.more_vert_rounded, color: TemaApp.colorTextoSecundario, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _mostrarOpcionesUsuario(Usuario usuario) {
    final authService = context.read<ServicioAutenticacion>();
    final usuariosService = context.read<ServicioUsuarios>();
    
    // No permitir modificar al propio usuario superadmin
    if (usuario.id == authService.usuarioActual?.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No puedes modificar tu propio usuario desde aquí'),
          backgroundColor: TemaApp.colorAdvertencia,
        ),
      );
      return;
    }
    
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
                // Info del usuario
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _colorRol(usuario.rol?.nombre).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          usuario.iniciales,
                          style: TextStyle(
                            color: _colorRol(usuario.rol?.nombre),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            usuario.nombreCompleto,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            usuario.email,
                            style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Opciones
                _buildOpcionMenu(
                  'Ver detalles',
                  'Información completa del usuario',
                  Icons.person_rounded,
                  TemaApp.colorPrimario,
                  () {
                    Navigator.pop(context);
                    context.push('/usuarios/${usuario.id}');
                  },
                ),
                const SizedBox(height: 12),
                _buildOpcionMenu(
                  'Cambiar rol',
                  'Modificar permisos del usuario',
                  Icons.admin_panel_settings_rounded,
                  const Color(0xFF6366F1),
                  () {
                    Navigator.pop(context);
                    _mostrarCambiarRol(usuario, usuariosService);
                  },
                ),
                const SizedBox(height: 12),
                _buildOpcionMenu(
                  usuario.activo ? 'Desactivar usuario' : 'Activar usuario',
                  usuario.activo ? 'El usuario no podrá acceder' : 'Restaurar acceso al usuario',
                  usuario.activo ? Icons.person_off_rounded : Icons.person_rounded,
                  usuario.activo ? TemaApp.colorAdvertencia : TemaApp.colorExito,
                  () async {
                    Navigator.pop(context);
                    await usuariosService.toggleActivo(usuario.id, !usuario.activo);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(usuario.activo ? 'Usuario desactivado' : 'Usuario activado'),
                          backgroundColor: TemaApp.colorExito,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                _buildOpcionMenu(
                  'Eliminar usuario',
                  'Esta acción no se puede deshacer',
                  Icons.delete_forever_rounded,
                  TemaApp.colorError,
                  () {
                    Navigator.pop(context);
                    _confirmarEliminar(usuario, usuariosService);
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

  Widget _buildOpcionMenu(String titulo, String subtitulo, IconData icono, Color color, VoidCallback onTap) {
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icono, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      subtitulo,
                      style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: color, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarCambiarRol(Usuario usuario, ServicioUsuarios usuariosService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar rol'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: usuariosService.roles.map((rol) {
            final seleccionado = usuario.rolId == rol.id;
            return ListTile(
              leading: Icon(
                _iconoRol(rol.nombre),
                color: seleccionado ? _colorRol(rol.nombre) : TemaApp.colorTextoSecundario,
              ),
              title: Text(
                rol.nombreFormateado,
                style: TextStyle(
                  fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal,
                  color: seleccionado ? _colorRol(rol.nombre) : null,
                ),
              ),
              trailing: seleccionado ? Icon(Icons.check_rounded, color: _colorRol(rol.nombre)) : null,
              onTap: () async {
                Navigator.pop(context);
                await usuariosService.cambiarRol(usuario.id, rol.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Rol cambiado a ${rol.nombreFormateado}'),
                      backgroundColor: TemaApp.colorExito,
                    ),
                  );
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(Usuario usuario, ServicioUsuarios usuariosService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar usuario?'),
        content: Text(
          '¿Estás seguro de que deseas eliminar a ${usuario.nombreCompleto}? Esta acción desactivará la cuenta del usuario.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await usuariosService.eliminarUsuario(usuario.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Usuario eliminado'),
                    backgroundColor: TemaApp.colorExito,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: TemaApp.colorError),
            child: const Text('Eliminar'),
          ),
        ],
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
                color: const Color(0xFFEC4899).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_outline_rounded,
                size: 64,
                color: const Color(0xFFEC4899).withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No hay usuarios',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                _busqueda.isNotEmpty || _rolFiltro != null
                    ? 'No se encontraron usuarios con los filtros aplicados.'
                    : 'Agrega usuarios para gestionar tu equipo.',
                textAlign: TextAlign.center,
                style: TextStyle(color: TemaApp.colorTextoSecundario),
              ),
            ),
            if (_busqueda.isNotEmpty || _rolFiltro != null) ...[
              const SizedBox(height: 24),
              TextButton(
                onPressed: () {
                  _busquedaController.clear();
                  setState(() {
                    _busqueda = '';
                    _rolFiltro = null;
                    _soloActivos = false;
                  });
                },
                child: const Text('Limpiar filtros'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _colorRol(String? rol) {
    switch (rol) {
      case 'superadmin':
        return TemaApp.colorError;
      case 'dueno':
        return const Color(0xFF6366F1);
      case 'empleado':
        return const Color(0xFF10B981);
      default:
        return TemaApp.colorTextoSecundario;
    }
  }

  IconData _iconoRol(String? rol) {
    switch (rol) {
      case 'superadmin':
        return Icons.admin_panel_settings_rounded;
      case 'dueno':
        return Icons.business_rounded;
      case 'empleado':
        return Icons.badge_rounded;
      default:
        return Icons.person_rounded;
    }
  }
}
