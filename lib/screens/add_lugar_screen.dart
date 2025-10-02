import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/lugar.dart';

class AddLugarScreen extends StatefulWidget {
  const AddLugarScreen({super.key});

  @override
  State<AddLugarScreen> createState() => _AddLugarScreenState();
}

class _AddLugarScreenState extends State<AddLugarScreen> {
  final _formKey = GlobalKey<FormState>();
  final DbHelper dbHelper = DbHelper();

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _ciudadController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();

  String? _imagenBase64;
  bool _saving = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _ciudadController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // necesario en Web para obtener bytes
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _imagenBase64 = base64Encode(result.files.single.bytes!);
      });
    }
  }

  Future<void> _guardarLugar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final nuevoLugar = Lugar(
      nombre: _nombreController.text.trim(),
      ciudad: _ciudadController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      imagen: _imagenBase64 ?? "", // se guarda en Base64
    );

    // [CORRECCIÓN] Usando el método correcto 'insertarLugar' de tu DbHelper
    await dbHelper.insertarLugar(nuevoLugar); 

    setState(() => _saving = false);
    if (mounted) Navigator.pop(context, true);
  }

  // Ahora acepta el color de fondo del tema como argumento
  InputDecoration _fieldDecoration({
    required String label, 
    IconData? icon, 
    required Color baseThemeColor
  }) {
    // Usamos el color de fondo del tema, pero lo aclaramos un poco 
    // para darle un ligero relieve al campo de texto.
    Color fillColor;

    // Si el color del tema es muy claro (como los que definiste), 
    // usamos un blanco más puro con opacidad. Si no, usamos un gris claro.
    if (baseThemeColor.computeLuminance() > 0.5) {
      fillColor = Colors.white.withOpacity(0.9);
    } else {
      fillColor = Colors.grey.shade200;
    }

    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon) : null,
      filled: true,
      fillColor: fillColor, // APLICA EL COLOR DINÁMICO
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  Widget _imagePreview(double maxWidth) {
    if (_imagenBase64 == null || _imagenBase64!.isEmpty) {
      return Container(
        width: maxWidth,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(child: Icon(Icons.image_outlined, size: 48, color: Colors.grey)),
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
    
    // OBTENEMOS EL COLOR DE FONDO DEL TEMA ACTUAL
    final Color scaffoldThemeColor = theme.scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Lugar'),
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
                              child: Icon(Icons.place, color: theme.colorScheme.primary, size: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Nuevo lugar', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text('Completa los campos para agregar un lugar', style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Campos
                        TextFormField(
                          controller: _nombreController,
                          // PASAMOS EL COLOR DEL TEMA
                          decoration: _fieldDecoration(label: "Nombre", icon: Icons.label, baseThemeColor: scaffoldThemeColor),
                          validator: (value) => (value == null || value.trim().isEmpty) ? "Ingrese un nombre" : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ciudadController,
                          // PASAMOS EL COLOR DEL TEMA
                          decoration: _fieldDecoration(label: "Ciudad", icon: Icons.location_city, baseThemeColor: scaffoldThemeColor),
                          validator: (value) => (value == null || value.trim().isEmpty) ? "Ingrese la ciudad" : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descripcionController,
                          // PASAMOS EL COLOR DEL TEMA
                          decoration: _fieldDecoration(label: "Descripción", icon: Icons.note, baseThemeColor: scaffoldThemeColor),
                          maxLines: 4,
                          validator: (value) => (value == null || value.trim().isEmpty) ? "Ingrese la descripción" : null,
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
                                      onPressed: _seleccionarImagen,
                                      icon: const Icon(Icons.photo_library),
                                      label: const Text('Seleccionar imagen'),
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
                                onPressed: _saving ? null : _guardarLugar,
                                child: _saving
                                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : const Text('Guardar'),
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
