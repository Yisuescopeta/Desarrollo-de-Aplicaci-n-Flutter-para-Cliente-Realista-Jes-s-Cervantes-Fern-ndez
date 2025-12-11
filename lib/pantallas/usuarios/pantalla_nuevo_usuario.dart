// Pantalla Nuevo Usuario
// Crear nuevo usuario (solo superadmin)

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_usuarios.dart';
import '../../componentes/campo_texto_personalizado.dart';
import '../../componentes/boton_primario.dart';

class PantallaNuevoUsuario extends StatefulWidget {
  const PantallaNuevoUsuario({super.key});

  @override
  State<PantallaNuevoUsuario> createState() => _PantallaNuevoUsuarioState();
}

class _PantallaNuevoUsuarioState extends State<PantallaNuevoUsuario> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _rolId;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _guardarUsuario() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rolId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un rol')),
      );
      return;
    }

    final usuariosService = context.read<ServicioUsuarios>();
    final usuario = await usuariosService.crearUsuario(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      nombre: _nombreController.text.trim(),
      apellido: _apellidoController.text.trim(),
      telefono: _telefonoController.text.trim(),
      rolId: _rolId!,
    );

    if (usuario != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Usuario "${usuario.nombreCompleto}" creado'), backgroundColor: TemaApp.colorExito),
      );
      context.pop();
    } else if (mounted && usuariosService.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(usuariosService.error!), backgroundColor: TemaApp.colorError),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuariosService = context.watch<ServicioUsuarios>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Usuario'),
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CampoTextoPersonalizado(
              controller: _nombreController,
              label: 'Nombre',
              prefixIcon: Icons.person_outline,
              validator: (v) => v!.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            CampoTextoPersonalizado(
              controller: _apellidoController,
              label: 'Apellido',
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            CampoTextoPersonalizado(
              controller: _emailController,
              label: 'Email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v!.isEmpty) return 'Requerido';
                if (!v.contains('@')) return 'Email inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            CampoTextoPersonalizado(
              controller: _telefonoController,
              label: 'Teléfono',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            CampoTextoPersonalizado(
              controller: _passwordController,
              label: 'Contraseña',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              validator: (v) {
                if (v!.isEmpty) return 'Requerido';
                if (v.length < 6) return 'Mínimo 6 caracteres';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _rolId,
              decoration: InputDecoration(
                labelText: 'Rol',
                prefixIcon: const Icon(Icons.admin_panel_settings_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: usuariosService.roles.map((r) => DropdownMenuItem(value: r.id, child: Text(r.nombreFormateado))).toList(),
              onChanged: (v) => setState(() => _rolId = v),
            ),
            const SizedBox(height: 32),
            BotonPrimario(
              texto: 'Crear Usuario',
              onPressed: _guardarUsuario,
              cargando: usuariosService.cargando,
              ancho: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
