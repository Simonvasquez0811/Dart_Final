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
      withData: true, // asegura bytes en Web
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.single;

      if (file.bytes != null) {
        setState(() {
          _imagenBase64 = base64Encode(file.bytes!);
        });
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

  // Nuevo método para decoración de campos, adaptándose al color de fondo del tema
  InputDecoration _fieldDecoration({
    required String label, 
    IconData? icon, 
    required Color baseThemeColor
  }) {
    // Definimos el color de fondo del campo de texto
    Color fillColor;
    
    // Si el color del tema es muy claro, usamos blanco con opacidad, sino un gris claro.
    if (baseThemeColor.computeLuminance() > 0.5) {
      fillColor = Colors.white.withOpacity(0.9);
    } else {
      fillColor = Colors.grey.shade200;
    }

    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon) : null,
      filled: true,
      fillColor: fillColor, // Aplicamos el color dinámico
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  Widget _imagePreview(double maxWidth) {
    if (_loadingImage) {
      return Container(
        width: maxWidth,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_imagenBase64 == null || _imagenBase64!.isEmpty) {
      return Container(
        width: maxWidth,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey)),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.memory(
        base64Decode(_imagenBase64!),
        width: maxWidth,
        height: 150,
        fit: BoxFit.cover,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 720;
    final maxCardWidth = isWide ? 700.0 : 520.0;

    // Obtenemos el color de fondo del tema actual
    final Color scaffoldThemeColor = theme.scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Lugar'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxCardWidth),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.edit, color: theme.colorScheme.primary, size: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Editar lugar', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text('Modifica los detalles del lugar seleccionado', style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Campos de texto
                        TextFormField(
                          controller: _nombreController,
                          decoration: _fieldDecoration(label: "Nombre", icon: Icons.label, baseThemeColor: scaffoldThemeColor),
                          validator: (value) => (value == null || value.trim().isEmpty) ? 'Ingrese un nombre' : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ciudadController,
                          decoration: _fieldDecoration(label: "Ciudad", icon: Icons.location_city, baseThemeColor: scaffoldThemeColor),
                          validator: (value) => (value == null || value.trim().isEmpty) ? 'Ingrese la ciudad' : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descripcionController,
                          decoration: _fieldDecoration(label: "Descripción", icon: Icons.note, baseThemeColor: scaffoldThemeColor),
                          maxLines: 4,
                          validator: (value) => (value == null || value.trim().isEmpty) ? 'Ingrese la descripción' : null,
                          textInputAction: TextInputAction.newline,
                        ),
                        const SizedBox(height: 16),

                        // Imagen: preview + botones
                        LayoutBuilder(builder: (context, constraints) {
                          final previewWidth = constraints.maxWidth;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _imagePreview(previewWidth),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _loadingImage ? null : _seleccionarImagen,
                                      icon: const Icon(Icons.photo_library),
                                      label: const Text('Cambiar imagen'),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  if (_imagenBase64 != null && _imagenBase64!.isNotEmpty)
                                    IconButton(
                                      onPressed: () => setState(() => _imagenBase64 = null),
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: 'Eliminar imagen',
                                    ),
                                ],
                              ),
                            ],
                          );
                        }),
                        
                        const SizedBox(height: 20),

                        // Botones guardar/cancelar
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
                                child: _saving
                                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : const Text('Guardar Cambios'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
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
