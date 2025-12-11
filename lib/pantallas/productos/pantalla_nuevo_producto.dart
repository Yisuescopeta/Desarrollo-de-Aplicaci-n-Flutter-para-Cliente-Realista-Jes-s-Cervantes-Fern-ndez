// Pantalla Nuevo Producto
// Formulario para crear un nuevo producto

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_productos.dart';
import '../../servicios/servicio_categorias.dart';
import '../../servicios/servicio_autenticacion.dart';
import '../../componentes/campo_texto_personalizado.dart';
import '../../componentes/boton_primario.dart';

class PantallaNuevoProducto extends StatefulWidget {
  const PantallaNuevoProducto({super.key});

  @override
  State<PantallaNuevoProducto> createState() => _PantallaNuevoProductoState();
}

class _PantallaNuevoProductoState extends State<PantallaNuevoProducto> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _costoController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _stockMinimoController = TextEditingController(text: '5');
  final _codigoBarrasController = TextEditingController();
  
  String? _categoriaId;

  @override
  void initState() {
    super.initState();
    context.read<ServicioCategorias>().cargarCategorias();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _costoController.dispose();
    _stockController.dispose();
    _stockMinimoController.dispose();
    _codigoBarrasController.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) return;

    final productosService = context.read<ServicioProductos>();
    final authService = context.read<ServicioAutenticacion>();

    final producto = await productosService.crearProducto(
      nombre: _nombreController.text,
      descripcion: _descripcionController.text,
      precio: double.parse(_precioController.text),
      costo: double.tryParse(_costoController.text),
      stock: int.parse(_stockController.text),
      stockMinimo: int.parse(_stockMinimoController.text),
      codigoBarras: _codigoBarrasController.text.isEmpty ? null : _codigoBarrasController.text,
      categoriaId: _categoriaId,
      createdBy: authService.usuarioActual?.id,
    );

    if (producto != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Producto "${producto.nombre}" creado'), backgroundColor: TemaApp.colorExito),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final productosService = context.watch<ServicioProductos>();
    final categoriasService = context.watch<ServicioCategorias>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Producto'),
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
                controller: _nombreController,
                label: 'Nombre del producto',
                prefixIcon: Icons.inventory_2_outlined,
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: CampoTextoPersonalizado(
                controller: _descripcionController,
                label: 'Descripción (opcional)',
                prefixIcon: Icons.description_outlined,
                maxLines: 2,
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Row(
                children: [
                  Expanded(
                    child: CampoTextoPersonalizado(
                      controller: _precioController,
                      label: 'Precio (€)',
                      prefixIcon: Icons.euro_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v!.isEmpty) return 'Requerido';
                        if (double.tryParse(v) == null) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CampoTextoPersonalizado(
                      controller: _costoController,
                      label: 'Costo (€)',
                      prefixIcon: Icons.money_off_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: Row(
                children: [
                  Expanded(
                    child: CampoTextoPersonalizado(
                      controller: _stockController,
                      label: 'Stock inicial',
                      prefixIcon: Icons.inventory_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CampoTextoPersonalizado(
                      controller: _stockMinimoController,
                      label: 'Stock mínimo',
                      prefixIcon: Icons.warning_amber_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: DropdownButtonFormField<String>(
                value: _categoriaId,
                decoration: InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: const Icon(Icons.category_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: categoriasService.categoriasActivas
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre)))
                    .toList(),
                onChanged: (v) => setState(() => _categoriaId = v),
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 500),
              child: Row(
                children: [
                  Expanded(
                    child: CampoTextoPersonalizado(
                      controller: _codigoBarrasController,
                      label: 'Código de barras (opcional)',
                      prefixIcon: Icons.qr_code_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: TemaApp.colorPrimario.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.qr_code_scanner_rounded, color: TemaApp.colorPrimario),
                      onPressed: () {}, // TODO: Escanear
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            FadeInUp(
              delay: const Duration(milliseconds: 600),
              child: BotonPrimario(
                texto: 'Crear Producto',
                onPressed: _guardarProducto,
                cargando: productosService.cargando,
                ancho: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
