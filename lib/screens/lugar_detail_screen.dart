import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/lugar.dart';

class LugarDetailScreen extends StatelessWidget {
  final Lugar lugar;

  const LugarDetailScreen({super.key, required this.lugar});

  // Widget para construir la imagen o el placeholder si no hay imagen válida.
  Widget _buildImage(double maxWidth) {
    if (lugar.imagen.isNotEmpty) {
      try {
        final bytes = base64Decode(lugar.imagen);
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
          child: Image.memory(
            bytes,
            width: maxWidth,
            height: 250, // Un poco más alta para que se luzca
            fit: BoxFit.cover,
          ),
        );
      } catch (_) {
        // Si no es Base64 válido, mostramos fallback
      }
    }

    // Fallback/Placeholder
    return Container(
      width: maxWidth,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Center(
        child: Icon(Icons.image_not_supported, size: 80, color: Colors.grey.shade600),
      ),
    );
  }

  // Widget para un encabezado con ícono
  Widget _buildHeader(String title, IconData icon, Color color, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 720;
    final maxCardWidth = isWide ? 800.0 : double.infinity; // Ocupa todo el ancho en móvil

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(lugar.nombre),
        centerTitle: true,
        // Hacemos el AppBar transparente para que la imagen se vea detrás
        backgroundColor: Colors.transparent, 
        elevation: 0,
        // Usamos un color de ícono claro para que contraste con la imagen
        iconTheme: const IconThemeData(color: Colors.white), 
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxCardWidth),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Imagen con fondo degradado para mejorar la visibilidad del AppBar
                Stack(
                  children: [
                    _buildImage(maxCardWidth),
                    // Degradado oscuro en la parte superior para el texto del AppBar
                    Container(
                      height: 250,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                        gradient: LinearGradient(
                          colors: [Colors.black54, Colors.transparent],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.5],
                        ),
                      ),
                    ),
                  ],
                ),
                
                // Contenido principal dentro de un Card simulado con padding
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Título principal
                      Text(
                        lugar.nombre,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          // Usamos el color primario si está en modo claro, blanco si es oscuro para mejor contraste.
                          color: theme.brightness == Brightness.light ? theme.colorScheme.primary : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Ciudad
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 20, color: theme.colorScheme.secondary),
                          const SizedBox(width: 8),
                          Text(
                            lugar.ciudad,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 30, thickness: 1),

                      // Descripción - Encabezado
                      _buildHeader('Descripción del Lugar', Icons.info_outline, theme.colorScheme.primary, context),
                      const SizedBox(height: 8),

                      // Descripción - Contenido
                      Text(
                        lugar.descripcion,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          // Le damos una altura de línea un poco más cómoda para la lectura
                          height: 1.5, 
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
