// Pantalla de Configuración
// Ajustes de la aplicación

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../proveedores/proveedor_tema.dart';
import '../../proveedores/proveedor_idioma.dart';
import '../../servicios/servicio_autenticacion.dart';

class PantallaConfiguracion extends StatelessWidget {
  const PantallaConfiguracion({super.key});

  @override
  Widget build(BuildContext context) {
    final temaProvider = context.watch<ProveedorTema>();
    final idiomaProvider = context.watch<ProveedorIdioma>();
    final authService = context.watch<ServicioAutenticacion>();

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FadeInDown(
            child: _buildSeccion(
              context,
              'Apariencia',
              [
                _buildOpcion(
                  context,
                  Icons.dark_mode_rounded,
                  'Tema oscuro',
                  subtitulo: temaProvider.esOscuro ? 'Activado' : 'Desactivado',
                  trailing: Switch(
                    value: temaProvider.esOscuro,
                    onChanged: (_) => temaProvider.alternarTema(),
                    activeColor: TemaApp.colorPrimario,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: _buildSeccion(
              context,
              'Idioma',
              [
                _buildOpcion(
                  context,
                  Icons.language_rounded,
                  'Idioma de la aplicación',
                  subtitulo: idiomaProvider.esEspanol ? 'Español' : 'English',
                  onTap: () => _mostrarSelectorIdioma(context, idiomaProvider),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: _buildSeccion(
              context,
              'Notificaciones',
              [
                _buildOpcion(
                  context,
                  Icons.notifications_rounded,
                  'Alertas de stock bajo',
                  subtitulo: 'Recibir notificaciones',
                  trailing: Switch(
                    value: true,
                    onChanged: (_) {},
                    activeColor: TemaApp.colorPrimario,
                  ),
                ),
                _buildOpcion(
                  context,
                  Icons.email_rounded,
                  'Informes por email',
                  subtitulo: 'Recibir resumen semanal',
                  trailing: Switch(
                    value: false,
                    onChanged: (_) {},
                    activeColor: TemaApp.colorPrimario,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _buildSeccion(
              context,
              'Datos',
              [
                _buildOpcion(
                  context,
                  Icons.backup_rounded,
                  'Sincronización',
                  subtitulo: 'En tiempo real',
                  trailing: const Icon(Icons.check_circle, color: TemaApp.colorExito),
                ),
                _buildOpcion(
                  context,
                  Icons.delete_outline_rounded,
                  'Borrar caché',
                  subtitulo: 'Liberar espacio',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Caché borrada')),
                    );
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: _buildSeccion(
              context,
              'Información',
              [
                _buildOpcion(
                  context,
                  Icons.info_outline_rounded,
                  'Versión',
                  subtitulo: '1.0.0',
                ),
                _buildOpcion(
                  context,
                  Icons.description_outlined,
                  'Términos y condiciones',
                  onTap: () {},
                ),
                _buildOpcion(
                  context,
                  Icons.privacy_tip_outlined,
                  'Política de privacidad',
                  onTap: () {},
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          FadeInUp(
            delay: const Duration(milliseconds: 500),
            child: TextButton.icon(
              onPressed: () => authService.cerrarSesion(),
              icon: const Icon(Icons.logout_rounded, color: TemaApp.colorError),
              label: const Text('Cerrar sesión', style: TextStyle(color: TemaApp.colorError)),
            ),
          ),
          
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildSeccion(BuildContext context, String titulo, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: TemaApp.sombraSuave,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              titulo,
              style: TextStyle(
                color: TemaApp.colorPrimario,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildOpcion(
    BuildContext context,
    IconData icono,
    String titulo, {
    String? subtitulo,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: TemaApp.colorPrimario.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icono, color: TemaApp.colorPrimario, size: 20),
      ),
      title: Text(titulo),
      subtitle: subtitulo != null ? Text(subtitulo, style: TextStyle(color: TemaApp.colorTextoSecundario, fontSize: 12)) : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded) : null),
      onTap: onTap,
    );
  }

  void _mostrarSelectorIdioma(BuildContext context, ProveedorIdioma provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Seleccionar idioma', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            ListTile(
              leading: const Text('🇪🇸', style: TextStyle(fontSize: 24)),
              title: const Text('Español'),
              trailing: provider.esEspanol ? const Icon(Icons.check, color: TemaApp.colorPrimario) : null,
              onTap: () {
                provider.cambiarIdioma('es');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Text('🇺🇸', style: TextStyle(fontSize: 24)),
              title: const Text('English'),
              trailing: !provider.esEspanol ? const Icon(Icons.check, color: TemaApp.colorPrimario) : null,
              onTap: () {
                provider.cambiarIdioma('en');
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
