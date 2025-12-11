// Pantalla de Perfil
// Ver y editar perfil del usuario con diseño moderno y animaciones

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../proveedores/proveedor_idioma.dart';
import '../../componentes/campo_texto_personalizado.dart';
import '../../componentes/boton_primario.dart';

class PantallaPerfil extends StatefulWidget {
  const PantallaPerfil({super.key});

  @override
  State<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends State<PantallaPerfil> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _apellidoController;
  late TextEditingController _telefonoController;
  bool _editando = false;
  bool _cargando = true;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController();
    _apellidoController = TextEditingController();
    _telefonoController = TextEditingController();
    
    // Configurar animación para el avatar
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    
    // Cargar datos del usuario
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatosUsuario();
    });
  }

  Future<void> _cargarDatosUsuario() async {
    final authService = context.read<ServicioAutenticacion>();
    
    // Si no hay usuario, intentar verificar la sesión
    if (authService.usuarioActual == null) {
      await authService.verificarSesion();
    }
    
    final usuario = authService.usuarioActual;
    if (usuario != null) {
      _nombreController.text = usuario.nombre;
      _apellidoController.text = usuario.apellido ?? '';
      _telefonoController.text = usuario.telefono ?? '';
    }
    
    if (mounted) {
      setState(() => _cargando = false);
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _telefonoController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = context.read<ServicioAutenticacion>();
    final exito = await authService.actualizarPerfil(
      nombre: _nombreController.text.trim(),
      apellido: _apellidoController.text.trim(),
      telefono: _telefonoController.text.trim(),
    );

    if (exito && mounted) {
      setState(() => _editando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 12),
              Text('Perfil actualizado correctamente'),
            ],
          ),
          backgroundColor: TemaApp.colorExito,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<ServicioAutenticacion>();
    final usuario = authService.usuarioActual;

    // Mostrar pantalla de carga mientras se obtienen los datos
    if (_cargando) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: TemaApp.gradienteOscuro,
          ),
          child: const Center(
            child: CircularProgressIndicator(color: TemaApp.colorPrimario),
          ),
        ),
      );
    }

    // Si después de cargar no hay usuario, mostrar pantalla de error elegante
    if (usuario == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: TemaApp.gradienteOscuro,
          ),
          child: SafeArea(
            child: Center(
              child: FadeInUp(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icono animado
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: TemaApp.colorError.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_off_rounded,
                        size: 64,
                        color: TemaApp.colorError,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Sesión no disponible',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 48),
                      child: Text(
                        'No se pudo cargar la información del usuario. Por favor, inicia sesión nuevamente.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TemaApp.colorTextoSecundario),
                      ),
                    ),
                    const SizedBox(height: 32),
                    BotonPrimario(
                      texto: 'Iniciar Sesión',
                      icono: Icons.login_rounded,
                      onPressed: () {
                        authService.cerrarSesion();
                        context.go('/auth/login');
                      },
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Volver'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar con gradiente y avatar
          _buildAppBarConAvatar(usuario),
          
          // Contenido
          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Tarjeta de información principal
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      child: _buildTarjetaInformacion(usuario),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Estadísticas del usuario
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: _buildEstadisticas(usuario),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Botones de edición o acciones
                    if (_editando)
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        child: _buildBotonesEdicion(),
                      )
                    else
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        child: _buildAccionesExtra(),
                      ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBarConAvatar(usuario) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: TemaApp.colorFondoOscuro,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
        onPressed: () => context.pop(),
      ),
      actions: [
        if (!_editando)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit_rounded, color: Colors.white),
              ),
              onPressed: () => setState(() => _editando = true),
            ),
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: TemaApp.gradienteDashboard,
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Avatar con animación
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          backgroundImage: usuario.fotoUrl != null 
                              ? NetworkImage(usuario.fotoUrl!) 
                              : null,
                          child: usuario.fotoUrl == null
                              ? Text(
                                  usuario.iniciales,
                                  style: const TextStyle(
                                    fontSize: 40,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      if (_editando)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: TemaApp.colorPrimario,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Nombre del usuario
                FadeInDown(
                  delay: const Duration(milliseconds: 300),
                  child: Text(
                    usuario.nombreCompleto,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Rol del usuario con badge
                FadeInDown(
                  delay: const Duration(milliseconds: 400),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          usuario.rol?.nombreFormateado ?? 'Usuario',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTarjetaInformacion(usuario) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TemaApp.colorBordeOscuro),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: TemaApp.colorPrimario.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_rounded, color: TemaApp.colorPrimario),
              ),
              const SizedBox(width: 12),
              Text(
                'Información Personal',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          if (_editando) ...[
            // Campos editables con animación
            FadeIn(
              child: CampoTextoPersonalizado(
                controller: _nombreController,
                label: 'Nombre',
                prefixIcon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? 'El nombre es requerido' : null,
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 100),
              child: CampoTextoPersonalizado(
                controller: _apellidoController,
                label: 'Apellido',
                prefixIcon: Icons.person_outline,
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 200),
              child: CampoTextoPersonalizado(
                controller: _telefonoController,
                label: 'Teléfono',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
            ),
          ] else ...[
            // Vista de información
            _buildFilaInfo(Icons.person_rounded, 'Nombre completo', usuario.nombreCompleto),
            const Divider(height: 24),
            _buildFilaInfo(Icons.email_rounded, 'Correo electrónico', usuario.email),
            if (usuario.telefono != null && usuario.telefono!.isNotEmpty) ...[
              const Divider(height: 24),
              _buildFilaInfo(Icons.phone_rounded, 'Teléfono', usuario.telefono!),
            ],
            const Divider(height: 24),
            _buildFilaInfo(
              Icons.calendar_today_rounded, 
              'Miembro desde', 
              _formatearFecha(usuario.createdAt),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilaInfo(IconData icono, String etiqueta, String valor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: TemaApp.colorPrimario.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icono, color: TemaApp.colorPrimario, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                style: TextStyle(
                  fontSize: 12,
                  color: TemaApp.colorTextoSecundario,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEstadisticas(usuario) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TemaApp.colorBordeOscuro),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: TemaApp.colorSecundario.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.analytics_rounded, color: TemaApp.colorSecundario),
              ),
              const SizedBox(width: 12),
              Text(
                'Actividad',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildEstadisticaItem(
                  'Estado',
                  usuario.activo ? 'Activo' : 'Inactivo',
                  usuario.activo ? TemaApp.colorExito : TemaApp.colorError,
                  Icons.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildEstadisticaItem(
                  'Último acceso',
                  usuario.ultimoAcceso != null 
                      ? _formatearFechaCorta(usuario.ultimoAcceso!)
                      : 'Ahora',
                  TemaApp.colorInfo,
                  Icons.access_time_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEstadisticaItem(String titulo, String valor, Color color, IconData icono) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: color, size: 14),
              const SizedBox(width: 6),
              Text(
                titulo,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonesEdicion() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _editando = false),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Cancelar'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: BotonPrimario(
            texto: 'Guardar Cambios',
            icono: Icons.check_rounded,
            onPressed: _guardarCambios,
          ),
        ),
      ],
    );
  }

  Widget _buildAccionesExtra() {
    final proveedorIdioma = context.watch<ProveedorIdioma>();
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TemaApp.colorBordeOscuro),
      ),
      child: Column(
        children: [
          // Selector de idioma
          _buildOpcionMenuConWidget(
            icono: Icons.language_rounded,
            titulo: proveedorIdioma.esEspanol ? 'Idioma' : 'Language',
            subtitulo: proveedorIdioma.esEspanol ? 'Español' : 'English',
            widget: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: TemaApp.colorPrimario.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    proveedorIdioma.esEspanol ? '🇪🇸 ES' : '🇺🇸 EN',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.swap_horiz_rounded, size: 16, color: TemaApp.colorPrimario),
                ],
              ),
            ),
            onTap: _mostrarSelectorIdioma,
          ),
          Divider(height: 1, color: TemaApp.colorBordeOscuro),
          _buildOpcionMenu(
            icono: Icons.lock_outline_rounded,
            titulo: proveedorIdioma.esEspanol ? 'Cambiar contraseña' : 'Change password',
            subtitulo: proveedorIdioma.esEspanol ? 'Actualiza tu contraseña de acceso' : 'Update your access password',
            onTap: _mostrarCambioPassword,
          ),
          Divider(height: 1, color: TemaApp.colorBordeOscuro),
          _buildOpcionMenu(
            icono: Icons.notifications_outlined,
            titulo: proveedorIdioma.esEspanol ? 'Notificaciones' : 'Notifications',
            subtitulo: proveedorIdioma.esEspanol ? 'Configura tus preferencias' : 'Configure your preferences',
            onTap: () {},
          ),
          Divider(height: 1, color: TemaApp.colorBordeOscuro),
          _buildOpcionMenu(
            icono: Icons.help_outline_rounded,
            titulo: proveedorIdioma.esEspanol ? 'Ayuda y soporte' : 'Help & support',
            subtitulo: proveedorIdioma.esEspanol ? 'Centro de ayuda' : 'Help center',
            onTap: () {},
          ),
          Divider(height: 1, color: TemaApp.colorBordeOscuro),
          _buildOpcionMenu(
            icono: Icons.logout_rounded,
            titulo: proveedorIdioma.esEspanol ? 'Cerrar sesión' : 'Log out',
            subtitulo: proveedorIdioma.esEspanol ? 'Salir de tu cuenta' : 'Sign out of your account',
            color: TemaApp.colorError,
            onTap: () {
              _mostrarConfirmacionCerrarSesion();
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildOpcionMenuConWidget({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required Widget widget,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (color ?? TemaApp.colorPrimario).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: color ?? TemaApp.colorPrimario, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color ?? TemaApp.colorTextoOscuro,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: TextStyle(
                        fontSize: 12,
                        color: TemaApp.colorTextoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              widget,
            ],
          ),
        ),
      ),
    );
  }
  
  void _mostrarSelectorIdioma() {
    final proveedorIdioma = context.read<ProveedorIdioma>();
    
    showModalBottomSheet(
      context: context,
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
                Text(
                  proveedorIdioma.esEspanol ? 'Seleccionar idioma' : 'Select language',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  proveedorIdioma.esEspanol 
                      ? 'Elige el idioma de la aplicación' 
                      : 'Choose the app language',
                  style: TextStyle(color: TemaApp.colorTextoSecundario),
                ),
                const SizedBox(height: 24),
                // Opción Español
                _buildOpcionIdioma(
                  bandera: '🇪🇸',
                  nombre: 'Español',
                  subtitulo: 'Spanish',
                  seleccionado: proveedorIdioma.esEspanol,
                  onTap: () {
                    proveedorIdioma.cambiarIdioma('es');
                    Navigator.pop(context);
                    _mostrarSnackBarIdioma('Idioma cambiado a Español');
                  },
                ),
                const SizedBox(height: 12),
                // Opción Inglés
                _buildOpcionIdioma(
                  bandera: '🇺🇸',
                  nombre: 'English',
                  subtitulo: 'Inglés',
                  seleccionado: !proveedorIdioma.esEspanol,
                  onTap: () {
                    proveedorIdioma.cambiarIdioma('en');
                    Navigator.pop(context);
                    _mostrarSnackBarIdioma('Language changed to English');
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
  
  Widget _buildOpcionIdioma({
    required String bandera,
    required String nombre,
    required String subtitulo,
    required bool seleccionado,
    required VoidCallback onTap,
  }) {
    return Material(
      color: seleccionado 
          ? TemaApp.colorPrimario.withOpacity(0.1) 
          : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: seleccionado ? TemaApp.colorPrimario : TemaApp.colorBordeOscuro,
              width: seleccionado ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(bandera, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: seleccionado ? TemaApp.colorPrimario : null,
                      ),
                    ),
                    Text(
                      subtitulo,
                      style: TextStyle(
                        fontSize: 13,
                        color: TemaApp.colorTextoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              if (seleccionado)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: TemaApp.colorPrimario,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _mostrarSnackBarIdioma(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.language_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Text(mensaje),
          ],
        ),
        backgroundColor: TemaApp.colorPrimario,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildOpcionMenu({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
    Color? color,
  }) {
    final colorFinal = color ?? TemaApp.colorTextoOscuro;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (color ?? TemaApp.colorPrimario).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: color ?? TemaApp.colorPrimario, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colorFinal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: TextStyle(
                        fontSize: 12,
                        color: TemaApp.colorTextoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: TemaApp.colorTextoSecundario,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarConfirmacionCerrarSesion() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: TemaApp.colorError.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.logout_rounded, color: TemaApp.colorError),
            ),
            const SizedBox(width: 12),
            const Text('Cerrar sesión'),
          ],
        ),
        content: const Text('¿Estás seguro de que deseas cerrar tu sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ServicioAutenticacion>().cerrarSesion();
              context.go('/auth/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: TemaApp.colorError,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  void _mostrarCambioPassword() {
    final controller = TextEditingController();
    final confirmarController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: TemaApp.colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.lock_rounded, color: TemaApp.colorPrimario),
            ),
            const SizedBox(width: 12),
            const Text('Cambiar contraseña'),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: controller,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Nueva contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.length < 6) {
                    return 'Mínimo 6 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmarController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirmar contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) {
                  if (v != controller.text) {
                    return 'Las contraseñas no coinciden';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await context.read<ServicioAutenticacion>().cambiarPassword(controller.text);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: const [
                          Icon(Icons.check_circle_rounded, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Contraseña actualizada correctamente'),
                        ],
                      ),
                      backgroundColor: TemaApp.colorExito,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return '${fecha.day} de ${meses[fecha.month - 1]} de ${fecha.year}';
  }

  String _formatearFechaCorta(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);
    
    if (diferencia.inMinutes < 1) return 'Ahora';
    if (diferencia.inMinutes < 60) return 'Hace ${diferencia.inMinutes} min';
    if (diferencia.inHours < 24) return 'Hace ${diferencia.inHours} h';
    if (diferencia.inDays < 7) return 'Hace ${diferencia.inDays} días';
    
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }
}
