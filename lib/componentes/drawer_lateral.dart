// Componente Drawer Lateral
// Menú lateral de navegación

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../configuracion/tema.dart';
import '../servicios/servicio_autenticacion.dart';
import '../proveedores/proveedor_tema.dart';
import '../proveedores/proveedor_idioma.dart';

class DrawerLateral extends StatelessWidget {
  const DrawerLateral({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<ServicioAutenticacion>();
    final temaProvider = context.watch<ProveedorTema>();
    final idioma = context.watch<ProveedorIdioma>();
    final usuario = authService.usuarioActual;

    return Drawer(
      child: Column(
        children: [
          // Cabecera con info del usuario
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 20),
            decoration: const BoxDecoration(
              gradient: TemaApp.gradientePrimario,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'MarketMove S.L',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Avatar y nombre
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      backgroundImage: usuario?.fotoUrl != null ? NetworkImage(usuario!.fotoUrl!) : null,
                      child: usuario?.fotoUrl == null
                          ? Text(usuario?.iniciales ?? 'U', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            usuario?.nombreCompleto ?? 'Usuario',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            usuario?.rol?.nombreFormateado ?? 'Rol',
                            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Opciones de navegación
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildOpcion(context, Icons.dashboard_rounded, idioma.t('dashboard'), () => context.go('/')),
                _buildOpcion(context, Icons.point_of_sale_rounded, idioma.t('sales'), () => context.go('/ventas')),
                _buildOpcion(context, Icons.receipt_long_rounded, idioma.t('expenses'), () => context.go('/gastos')),
                _buildOpcion(context, Icons.inventory_2_rounded, idioma.t('products'), () => context.go('/productos')),
                _buildOpcion(context, Icons.analytics_rounded, idioma.t('reports'), () => context.go('/reportes')),
                
                const Divider(height: 32),
                
                if (usuario?.esSuperAdmin == true || usuario?.esDueno == true)
                  _buildOpcion(context, Icons.people_rounded, idioma.t('users'), () => context.go('/usuarios')),
                
                _buildOpcion(context, Icons.notifications_rounded, idioma.t('alerts'), () => context.go('/alertas')),
                _buildOpcion(context, Icons.person_rounded, idioma.traducir('Mi Perfil', 'My Profile'), () => context.go('/perfil')),
                _buildOpcion(context, Icons.settings_rounded, idioma.t('settings'), () => context.go('/configuracion')),
              ],
            ),
          ),

          // Tema oscuro toggle
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.dark_mode_rounded),
                const SizedBox(width: 12),
                Text(idioma.traducir('Tema oscuro', 'Dark theme')),
                const Spacer(),
                Switch(
                  value: temaProvider.esOscuro,
                  onChanged: (_) => temaProvider.alternarTema(),
                  activeColor: TemaApp.colorPrimario,
                ),
              ],
            ),
          ),

          // Cerrar sesión
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ListTile(
              leading: const Icon(Icons.logout_rounded, color: TemaApp.colorError),
              title: Text(idioma.t('logout'), style: const TextStyle(color: TemaApp.colorError)),
              onTap: () {
                authService.cerrarSesion();
                context.go('/auth/login');
              },
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: TemaApp.colorError.withOpacity(0.05),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcion(BuildContext context, IconData icono, String texto, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icono, color: TemaApp.colorTextoSecundario),
      title: Text(texto),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
