import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/lugar.dart';
import '../database/db_helper.dart';

class EditLugarScreen extends StatefulWidget {
  final int index;
  final Lugar lugar;

  const EditLugarScreen({super.key, required this.index, required this.lugar});

  @override
  State<EditLugarScreen> createState() => _EditLugarScreenState();
}

class _EditLugarScreenState extends State<EditLugarScreen> {
  final _formKey = GlobalKey<FormState>();
  final DbHelper dbHelper = DbHelper();

  late TextEditingController _nombreController;
  late TextEditingController _ciudadController;
  late TextEditingController _descripcionController;

  String? _imagenBase64;
  bool _saving = false;
  bool _loadingImage = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.lugar.nombre);
    _ciudadController = TextEditingController(text: widget.lugar.ciudad);
    _descripcionController = TextEditingController(text: widget.lugar.descripcion);

    // Si el campo imagen ya contiene base64 válido, úsalo; si no, déjalo vacío.
    final img = widget.lugar.imagen;
    if (img.isNotEmpty) {
      try {
        base64Decode(img);
        _imagenBase64 = img;
      } catch (_) {
        _imagenBase64 = null;
      }
    } else {
      _imagenBase64 = null;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _ciudadController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    setState(() => _loadingImage = true);

    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // asegura bytes en Web; no accedas a .path en Web
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.single;

      // Siempre priorizamos bytes (works on Web, mobile when withData true)
      if (file.bytes != null) {
        setState(() {
          _imagenBase64 = base64Encode(file.bytes!);
        });
      } else {
        // Si bytes es nulo (raro cuando withData:true), y estamos en móvil/desktop,
        // evitamos cualquier lectura basada en path según tu petición "sin readline".
        // Por lo tanto no hacemos nada más aquí.
      }
    }

    setState(() => _loadingImage = false);
  }

  Future<void> _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final updatedLugar = Lugar(
      nombre: _nombreController.text.trim(),
      ciudad: _ciudadController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      imagen: _imagenBase64 ?? "",
    );

    await dbHelper.actualizarLugar(widget.index, updatedLugar);

    setState(() => _saving = false);
    if (mounted) Navigator.pop(context, true);
  }

  Widget _imagePreview() {
    if (_loadingImage) {
      return Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_imagenBase64 == null || _imagenBase64!.isEmpty) {
      return Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey)),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.memory(
        base64Decode(_imagenBase64!),
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 720;
    final maxWidth = isWide ? 700.0 : 520.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Lugar'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.edit, size: 28, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 12),
                            Text('Editar lugar', style: Theme.of(context).textTheme.titleLarge),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _nombreController,
                          decoration: InputDecoration(
                            labelText: 'Nombre',
                            prefixIcon: const Icon(Icons.label),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          validator: (value) => (value == null || value.trim().isEmpty) ? 'Ingrese un nombre' : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ciudadController,
                          decoration: InputDecoration(
                            labelText: 'Ciudad',
                            prefixIcon: const Icon(Icons.location_city),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          validator: (value) => (value == null || value.trim().isEmpty) ? 'Ingrese la ciudad' : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descripcionController,
                          decoration: InputDecoration(
                            labelText: 'Descripción',
                            prefixIcon: const Icon(Icons.note),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          maxLines: 4,
                          textInputAction: TextInputAction.newline,
                        ),
                        const SizedBox(height: 16),
                        _imagePreview(),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _seleccionarImagen,
                                icon: const Icon(Icons.photo_library),
                                label: const Text('Seleccionar imagen'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (_imagenBase64 != null && _imagenBase64!.isNotEmpty)
                              IconButton(
                                tooltip: 'Eliminar imagen',
                                onPressed: () => setState(() => _imagenBase64 = null),
                                icon: const Icon(Icons.delete_outline),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _saving ? null : () => Navigator.pop(context),
                                child: const Text('Cancelar'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _saving ? null : _guardarCambios,
                                child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Guardar Cambios'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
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
          ),
        ),
      ),
    );
  }
}
