// Pantalla de Categorías
// Gestión de categorías de productos

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../configuracion/tema.dart';
import '../../servicios/servicio_categorias.dart';
import '../../modelos/categoria.dart';

class PantallaCategorias extends StatefulWidget {
  const PantallaCategorias({super.key});

  @override
  State<PantallaCategorias> createState() => _PantallaCategoriasState();
}

class _PantallaCategoriasState extends State<PantallaCategorias> {
  @override
  void initState() {
    super.initState();
    context.read<ServicioCategorias>().cargarCategorias();
  }

  @override
  Widget build(BuildContext context) {
    final categoriasService = context.watch<ServicioCategorias>();

    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogoCategoria(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva'),
      ),
      body: categoriasService.categorias.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category_outlined, size: 80, color: TemaApp.colorTextoSecundario.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  Text('No hay categorías', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: categoriasService.categorias.length,
              itemBuilder: (context, index) {
                final categoria = categoriasService.categorias[index];
                return FadeInUp(
                  delay: Duration(milliseconds: index * 50),
                  child: _buildTarjetaCategoria(categoria),
                );
              },
            ),
    );
  }

  Widget _buildTarjetaCategoria(Categoria categoria) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: TemaApp.sombraSuave,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: categoria.colorFlutter.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.category_rounded, color: categoria.colorFlutter),
        ),
        title: Text(categoria.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: categoria.descripcion != null ? Text(categoria.descripcion!, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'editar', child: Text('Editar')),
            PopupMenuItem(
              value: 'eliminar',
              child: Text('Eliminar', style: TextStyle(color: TemaApp.colorError)),
            ),
          ],
          onSelected: (v) {
            if (v == 'editar') _mostrarDialogoCategoria(categoria);
            if (v == 'eliminar') _eliminarCategoria(categoria);
          },
        ),
      ),
    );
  }

  void _mostrarDialogoCategoria([Categoria? categoria]) {
    final nombreController = TextEditingController(text: categoria?.nombre);
    final descripcionController = TextEditingController(text: categoria?.descripcion);
    String colorSeleccionado = categoria?.color ?? '#6366F1';
    final categoriasService = context.read<ServicioCategorias>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(categoria == null ? 'Nueva Categoría' : 'Editar Categoría'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descripcionController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                const SizedBox(height: 16),
                const Text('Color'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categoriasService.coloresPredefinidos.map((color) {
                    final seleccionado = color == colorSeleccionado;
                    return GestureDetector(
                      onTap: () => setDialogState(() => colorSeleccionado = color),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                          shape: BoxShape.circle,
                          border: seleccionado ? Border.all(color: Colors.black, width: 3) : null,
                        ),
                        child: seleccionado ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            TextButton(
              onPressed: () async {
                if (nombreController.text.isNotEmpty) {
                  if (categoria == null) {
                    await categoriasService.crearCategoria(
                      nombre: nombreController.text,
                      descripcion: descripcionController.text,
                      color: colorSeleccionado,
                    );
                  } else {
                    await categoriasService.actualizarCategoria(
                      categoria.copyWith(
                        nombre: nombreController.text,
                        descripcion: descripcionController.text,
                        color: colorSeleccionado,
                      ),
                    );
                  }
                  if (mounted) Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _eliminarCategoria(Categoria categoria) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar categoría'),
        content: Text('¿Eliminar "${categoria.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              await context.read<ServicioCategorias>().eliminarCategoria(categoria.id);
              if (mounted) Navigator.pop(context);
            },
            child: Text('Eliminar', style: TextStyle(color: TemaApp.colorError)),
          ),
        ],
      ),
    );
  }
}
