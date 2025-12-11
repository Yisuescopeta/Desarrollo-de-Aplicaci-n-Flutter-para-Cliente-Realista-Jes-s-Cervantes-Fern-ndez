// Pantalla Nuevo Gasto
// Formulario para crear un nuevo gasto

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_gastos.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../componentes/campo_texto_personalizado.dart';
import '../../componentes/boton_primario.dart';
import '../../modelos/metodo_pago.dart';

class PantallaNuevoGasto extends StatefulWidget {
  const PantallaNuevoGasto({super.key});

  @override
  State<PantallaNuevoGasto> createState() => _PantallaNuevoGastoState();
}

class _PantallaNuevoGastoState extends State<PantallaNuevoGasto> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _importeController = TextEditingController();
  final _cantidadController = TextEditingController(text: '1');
  final _comentariosController = TextEditingController();

  String? _metodoPagoId;
  String? _categoria;
  File? _foto;

  List<MetodoPago> _metodosPago = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cargarMetodosPago();
      }
    });
  }

  Future<void> _cargarMetodosPago() async {
    final gastosService = context.read<ServicioGastos>();
    await gastosService.cargarMetodosPago();
    if (!mounted) return;
    setState(() {
      _metodosPago = gastosService.metodosPago;
      if (_metodosPago.isNotEmpty) {
        _metodoPagoId ??= _metodosPago.first.id;
      }
    });
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _importeController.dispose();
    _cantidadController.dispose();
    _comentariosController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFoto() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      final imagen = await picker.pickImage(source: source, maxWidth: 1024);
      if (imagen != null) {
        setState(() => _foto = File(imagen.path));
      }
    }
  }

  Future<void> _guardarGasto() async {
    if (!_formKey.currentState!.validate()) return;

    if (_metodoPagoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Selecciona un método de pago'),
          backgroundColor: TemaApp.colorError,
        ),
      );
      return;
    }

    final gastosService = context.read<ServicioGastos>();
    final authService = context.read<ServicioAutenticacion>();

    // Verificar que el usuario esté autenticado
    if (authService.usuarioActual == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Sesión expirada. Por favor, vuelve a iniciar sesión.'),
          backgroundColor: TemaApp.colorError,
        ),
      );
      return;
    }

    final gasto = await gastosService.crearGasto(
      importe: double.parse(_importeController.text),
      descripcion: _descripcionController.text,
      cantidad: int.parse(_cantidadController.text),
      metodoPagoId: _metodoPagoId!,
      categoria: _categoria,
      comentarios: _comentariosController.text,
      foto: _foto,
      usuarioId: authService.usuarioActual!.id,
    );

    if (gasto != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gasto registrado'), backgroundColor: TemaApp.colorExito),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(gastosService.error ?? 'Error al registrar el gasto'),
          backgroundColor: TemaApp.colorError,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gastosService = context.watch<ServicioGastos>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Gasto'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FadeInUp(
              child: CampoTextoPersonalizado(
                controller: _descripcionController,
                label: 'Descripción',
                prefixIcon: Icons.description_outlined,
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CampoTextoPersonalizado(
                      controller: _importeController,
                      label: 'Importe (€)',
                      prefixIcon: Icons.euro_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v!.isEmpty) return 'Requerido';
                        if (double.tryParse(v) == null) return 'Número inválido';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CampoTextoPersonalizado(
                      controller: _cantidadController,
                      label: 'Cantidad',
                      prefixIcon: Icons.numbers_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: DropdownButtonFormField<String>(
                value: _metodoPagoId,
                decoration: InputDecoration(
                  labelText: 'Método de pago',
                  prefixIcon: const Icon(Icons.payment_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _metodosPago
                    .map((m) => DropdownMenuItem<String>(
                          value: m.id,
                          child: Text(m.nombre),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _metodoPagoId = v),
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: DropdownButtonFormField<String>(
                value: _categoria,
                decoration: InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: const Icon(Icons.category_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: gastosService.categoriasPredefinidas
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _categoria = v),
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: CampoTextoPersonalizado(
                controller: _comentariosController,
                label: 'Comentarios (opcional)',
                prefixIcon: Icons.comment_outlined,
                maxLines: 3,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Foto adjunta
            FadeInUp(
              delay: const Duration(milliseconds: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Adjuntar foto (opcional)', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _seleccionarFoto,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: TemaApp.colorBorde.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: TemaApp.colorBorde, style: BorderStyle.solid),
                        image: _foto != null ? DecorationImage(image: FileImage(_foto!), fit: BoxFit.cover) : null,
                      ),
                      child: _foto == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_rounded, size: 40, color: TemaApp.colorTextoSecundario),
                                const SizedBox(height: 8),
                                Text('Toca para agregar', style: TextStyle(color: TemaApp.colorTextoSecundario)),
                              ],
                            )
                          : null,
                    ),
                  ),
                  if (_foto != null)
                    TextButton.icon(
                      onPressed: () => setState(() => _foto = null),
                      icon: const Icon(Icons.delete_outline, color: TemaApp.colorError),
                      label: const Text('Eliminar foto', style: TextStyle(color: TemaApp.colorError)),
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            FadeInUp(
              delay: const Duration(milliseconds: 600),
              child: BotonPrimario(
                texto: 'Guardar Gasto',
                onPressed: _guardarGasto,
                cargando: gastosService.cargando,
                ancho: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
