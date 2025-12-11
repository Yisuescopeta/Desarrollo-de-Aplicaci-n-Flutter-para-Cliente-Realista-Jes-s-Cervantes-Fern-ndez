// Pantalla Detalle Usuario
// Ver y editar información de usuario

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_usuarios.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../modelos/usuario.dart';

class PantallaDetalleUsuario extends StatefulWidget {
  final String idUsuario;

  const PantallaDetalleUsuario({super.key, required this.idUsuario});

  @override
  State<PantallaDetalleUsuario> createState() => _PantallaDetalleUsuarioState();
}

class _PantallaDetalleUsuarioState extends State<PantallaDetalleUsuario> {
  Usuario? _usuario;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final usuario = await context.read<ServicioUsuarios>().obtenerUsuario(widget.idUsuario);
    setState(() {
      _usuario = usuario;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<ServicioAutenticacion>();
    final esSuperAdmin = authService.usuarioActual?.esSuperAdmin == true;

    if (_cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Usuario')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_usuario == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Usuario')),
        body: const Center(child: Text('Usuario no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_usuario!.nombreCompleto),
        actions: [
          if (esSuperAdmin)
            PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(_usuario!.activo ? 'Desactivar' : 'Activar'),
                ),
                const PopupMenuItem(value: 'cambiar_rol', child: Text('Cambiar rol')),
              ],
              onSelected: (v) {
                if (v == 'toggle') _toggleActivo();
                if (v == 'cambiar_rol') _cambiarRol();
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FadeInDown(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: TemaApp.sombraSuave,
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: TemaApp.colorPrimario.withOpacity(0.1),
                      backgroundImage: _usuario!.fotoUrl != null ? NetworkImage(_usuario!.fotoUrl!) : null,
                      child: _usuario!.fotoUrl == null
                          ? Text(_usuario!.iniciales, style: const TextStyle(fontSize: 32, color: TemaApp.colorPrimario, fontWeight: FontWeight.bold))
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(_usuario!.nombreCompleto, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(_usuario!.email, style: TextStyle(color: TemaApp.colorTextoSecundario)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: TemaApp.colorPrimario.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(_usuario!.rol?.nombreFormateado ?? 'Sin rol', style: const TextStyle(color: TemaApp.colorPrimario, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: (_usuario!.activo ? TemaApp.colorExito : TemaApp.colorError).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _usuario!.activo ? 'Activo' : 'Inactivo',
                            style: TextStyle(color: _usuario!.activo ? TemaApp.colorExito : TemaApp.colorError, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: _buildSeccion('Información', [
                if (_usuario!.telefono != null) _buildFila(Icons.phone_outlined, 'Teléfono', _usuario!.telefono!),
                _buildFila(Icons.language_rounded, 'Idioma', _usuario!.idioma == 'es' ? 'Español' : 'English'),
                if (_usuario!.ultimoAcceso != null)
                  _buildFila(Icons.access_time_rounded, 'Último acceso', DateFormat('dd/MM/yyyy HH:mm').format(_usuario!.ultimoAcceso!)),
                _buildFila(Icons.calendar_today_rounded, 'Registrado', DateFormat('dd/MM/yyyy').format(_usuario!.createdAt)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccion(String titulo, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: TemaApp.sombraSuave,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFila(IconData icono, String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icono, size: 20, color: TemaApp.colorTextoSecundario),
          const SizedBox(width: 12),
          Text(etiqueta, style: TextStyle(color: TemaApp.colorTextoSecundario)),
          const Spacer(),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _toggleActivo() async {
    await context.read<ServicioUsuarios>().toggleActivo(widget.idUsuario, !_usuario!.activo);
    _cargarUsuario();
  }

  void _cambiarRol() {
    final usuariosService = context.read<ServicioUsuarios>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar rol'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: usuariosService.roles.map((r) => ListTile(
            title: Text(r.nombreFormateado),
            selected: r.id == _usuario!.rolId,
            onTap: () async {
              Navigator.pop(context);
              await usuariosService.cambiarRol(widget.idUsuario, r.id);
              _cargarUsuario();
            },
          )).toList(),
        ),
      ),
    );
  }
}
