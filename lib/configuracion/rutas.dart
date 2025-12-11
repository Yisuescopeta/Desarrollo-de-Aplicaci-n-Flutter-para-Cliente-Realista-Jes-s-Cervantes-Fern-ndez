// Configuración de rutas de la aplicación
// Sistema de navegación con GoRouter

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../pantallas/autenticacion/pantalla_login.dart';
import '../pantallas/autenticacion/pantalla_registro.dart';
import '../pantallas/autenticacion/pantalla_recuperar_password.dart';
import '../pantallas/autenticacion/pantalla_verificacion.dart';
import '../pantallas/principal/pantalla_principal.dart';
import '../pantallas/dashboard/pantalla_dashboard.dart';
import '../pantallas/ventas/pantalla_ventas.dart';
import '../pantallas/ventas/pantalla_nueva_venta.dart';
import '../pantallas/ventas/pantalla_detalle_venta.dart';
import '../pantallas/gastos/pantalla_gastos.dart';
import '../pantallas/gastos/pantalla_nuevo_gasto.dart';
import '../pantallas/gastos/pantalla_detalle_gasto.dart';
import '../pantallas/productos/pantalla_productos.dart';
import '../pantallas/productos/pantalla_nuevo_producto.dart';
import '../pantallas/productos/pantalla_detalle_producto.dart';
import '../pantallas/productos/pantalla_categorias.dart';
import '../pantallas/usuarios/pantalla_usuarios.dart';
import '../pantallas/usuarios/pantalla_nuevo_usuario.dart';
import '../pantallas/usuarios/pantalla_detalle_usuario.dart';
import '../pantallas/reportes/pantalla_reportes.dart';
import '../pantallas/configuracion/pantalla_configuracion.dart';
import '../pantallas/perfil/pantalla_perfil.dart';
import '../pantallas/alertas/pantalla_alertas.dart';
import '../pantallas/splash/pantalla_splash.dart';

/// Clave global para el navegador
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Configuración de rutas de la aplicación
final GoRouter rutasApp = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  debugLogDiagnostics: true,
  
  // Redirección basada en autenticación
  redirect: (BuildContext context, GoRouterState state) {
    final session = Supabase.instance.client.auth.currentSession;
    final estaAutenticado = session != null;
    final enRutaAuth = state.matchedLocation.startsWith('/auth');
    final enSplash = state.matchedLocation == '/splash';
    
    // Si está en splash, no redirigir
    if (enSplash) return null;
    
    // Si no está autenticado y no está en ruta de auth, redirigir a login
    if (!estaAutenticado && !enRutaAuth) {
      return '/auth/login';
    }
    
    // Si está autenticado y está en ruta de auth, redirigir a dashboard
    if (estaAutenticado && enRutaAuth) {
      return '/';
    }
    
    return null;
  },
  
  // Definición de rutas
  routes: [
    // Splash screen
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const PantallaSplash(),
    ),
    
    // Rutas de autenticación
    GoRoute(
      path: '/auth/login',
      name: 'login',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const PantallaLogin(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),
    GoRoute(
      path: '/auth/registro',
      name: 'registro',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const PantallaRegistro(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/auth/recuperar',
      name: 'recuperar',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const PantallaRecuperarPassword(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/auth/verificacion',
      name: 'verificacion',
      builder: (context, state) => const PantallaVerificacion(),
    ),
    
    // Rutas de creación fuera del ShellRoute para evitar que el FAB se muestre
    GoRoute(
      path: '/ventas/nueva',
      name: 'nuevaVentaFullscreen',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const PantallaNuevaVenta(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutQuart)),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/gastos/nuevo',
      name: 'nuevoGastoFullscreen',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const PantallaNuevoGasto(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutQuart)),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/productos/nuevo',
      name: 'nuevoProductoFullscreen',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const PantallaNuevoProducto(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutQuart)),
            child: child,
          );
        },
      ),
    ),
    
    // Shell Route para la navegación principal con bottom bar
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => PantallaPrincipal(child: child),
      routes: [
        // Dashboard
        GoRoute(
          path: '/',
          name: 'dashboard',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const PantallaDashboard(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        
        // Ventas
        GoRoute(
          path: '/ventas',
          name: 'ventas',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const PantallaVentas(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          routes: [
            GoRoute(
              path: ':id',
              name: 'detalleVenta',
              builder: (context, state) => PantallaDetalleVenta(
                idVenta: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        
        // Gastos
        GoRoute(
          path: '/gastos',
          name: 'gastos',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const PantallaGastos(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          routes: [
            GoRoute(
              path: ':id',
              name: 'detalleGasto',
              builder: (context, state) => PantallaDetalleGasto(
                idGasto: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        
        // Productos
        GoRoute(
          path: '/productos',
          name: 'productos',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const PantallaProductos(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          routes: [
            GoRoute(
              path: 'categorias',
              name: 'categorias',
              builder: (context, state) => const PantallaCategorias(),
            ),
            GoRoute(
              path: ':id',
              name: 'detalleProducto',
              builder: (context, state) => PantallaDetalleProducto(
                idProducto: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        
        // Usuarios (solo para admin/dueño)
        GoRoute(
          path: '/usuarios',
          name: 'usuarios',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const PantallaUsuarios(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          routes: [
            GoRoute(
              path: 'nuevo',
              name: 'nuevoUsuario',
              builder: (context, state) => const PantallaNuevoUsuario(),
            ),
            GoRoute(
              path: ':id',
              name: 'detalleUsuario',
              builder: (context, state) => PantallaDetalleUsuario(
                idUsuario: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        
        // Reportes
        GoRoute(
          path: '/reportes',
          name: 'reportes',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const PantallaReportes(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        
        // Alertas
        GoRoute(
          path: '/alertas',
          name: 'alertas',
          builder: (context, state) => const PantallaAlertas(),
        ),
        
        // Configuración
        GoRoute(
          path: '/configuracion',
          name: 'configuracion',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const PantallaConfiguracion(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        
        // Perfil
        GoRoute(
          path: '/perfil',
          name: 'perfil',
          builder: (context, state) => const PantallaPerfil(),
        ),
      ],
    ),
  ],
  
  // Página de error
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Página no encontrada',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            state.error?.message ?? 'Ha ocurrido un error',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Volver al inicio'),
          ),
        ],
      ),
    ),
  ),
);
